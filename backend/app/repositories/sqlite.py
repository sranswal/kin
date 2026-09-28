import json
import os
import sqlite3
import uuid
from contextlib import contextmanager
from datetime import datetime, timezone
from pathlib import Path

from app.models.character import KinCharacter
from app.models.demo_character import raj
from app.models.memory import CharacterMemory
from app.models.session import (
    CharacterRelationship,
    ConversationSession,
    SessionStatus,
)
from app.repositories.base import (
    CharacterRepository,
    MemoryRepository,
    RelationshipRepository,
    SessionRepository,
)


def _get_default_db_path() -> str:
    base_dir = Path(__file__).resolve().parent.parent.parent
    data_dir = base_dir / "data"
    data_dir.mkdir(parents=True, exist_ok=True)
    return str(data_dir / "kin.db")


class SQLiteCharacterRepository(CharacterRepository):
    """SQLite implementation of CharacterRepository."""

    def __init__(self, db_path: str | Path | None = None) -> None:
        self.db_path = str(db_path) if db_path is not None else _get_default_db_path()
        self._init_db()
        self._seed_demo_characters()

    @contextmanager
    def _get_connection(self):
        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        try:
            yield conn
        finally:
            conn.close()

    def _init_db(self) -> None:
        with self._get_connection() as conn:
            conn.execute(
                """
                CREATE TABLE IF NOT EXISTS characters (
                    id TEXT PRIMARY KEY,
                    name TEXT NOT NULL,
                    role TEXT NOT NULL,
                    data TEXT NOT NULL,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                );
                """
            )
            conn.commit()

    def _seed_demo_characters(self) -> None:
        with self._get_connection() as conn:
            cursor = conn.execute("SELECT COUNT(*) FROM characters;")
            count = cursor.fetchone()[0]
            if count == 0:
                # Seed demo character (Raj) as ordinary character row
                conn.execute(
                    """
                    INSERT INTO characters (id, name, role, data)
                    VALUES (?, ?, ?, ?);
                    """,
                    (raj.id, raj.name, raj.role, raj.model_dump_json()),
                )
                conn.commit()

            # Ensure all characters (seeded or existing) have a persistent voice assigned
            from app.services.voice_selector import VoiceSelector

            cursor = conn.execute("SELECT id, data FROM characters;")
            rows = cursor.fetchall()
            for row in rows:
                char_id = row["id"]
                char_obj = KinCharacter.model_validate_json(row["data"])
                if not char_obj.voice.voice_id:
                    selected_voice = VoiceSelector.determine_voice(char_obj)
                    char_obj.voice.voice_id = selected_voice
                    char_obj.voice.provider = "gemini"
                    conn.execute(
                        "UPDATE characters SET data = ? WHERE id = ?;",
                        (char_obj.model_dump_json(), char_id),
                    )
            conn.commit()


    def get(self, character_id: str) -> KinCharacter | None:
        with self._get_connection() as conn:
            cursor = conn.execute(
                "SELECT data FROM characters WHERE id = ?;",
                (character_id,),
            )
            row = cursor.fetchone()
            if row is None:
                return None
            return KinCharacter.model_validate_json(row["data"])

    def list(self) -> list[KinCharacter]:
        with self._get_connection() as conn:
            cursor = conn.execute(
                "SELECT data FROM characters ORDER BY created_at ASC;"
            )
            rows = cursor.fetchall()
            return [KinCharacter.model_validate_json(row["data"]) for row in rows]

    def create(self, character: KinCharacter) -> KinCharacter:
        with self._get_connection() as conn:
            try:
                conn.execute(
                    """
                    INSERT INTO characters (id, name, role, data)
                    VALUES (?, ?, ?, ?);
                    """,
                    (
                        character.id,
                        character.name,
                        character.role,
                        character.model_dump_json(),
                    ),
                )
                conn.commit()
            except sqlite3.IntegrityError as exc:
                raise ValueError(
                    f"Character with id '{character.id}' already exists."
                ) from exc
            return character

    def update(self, character: KinCharacter) -> KinCharacter:
        with self._get_connection() as conn:
            cursor = conn.execute(
                """
                UPDATE characters
                SET name = ?, role = ?, data = ?, updated_at = CURRENT_TIMESTAMP
                WHERE id = ?;
                """,
                (
                    character.name,
                    character.role,
                    character.model_dump_json(),
                    character.id,
                ),
            )
            conn.commit()
            if cursor.rowcount == 0:
                raise KeyError(f"Character with id '{character.id}' not found.")
            return character

    def delete(self, character_id: str) -> bool:
        with self._get_connection() as conn:
            cursor = conn.execute(
                "DELETE FROM characters WHERE id = ?;",
                (character_id,),
            )
            conn.commit()
            return cursor.rowcount > 0


class SQLiteMemoryRepository(MemoryRepository):
    """SQLite implementation of MemoryRepository."""

    def __init__(self, db_path: str | Path | None = None) -> None:
        self.db_path = str(db_path) if db_path is not None else _get_default_db_path()
        self._init_db()

    @contextmanager
    def _get_connection(self):
        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        try:
            yield conn
        finally:
            conn.close()

    def _init_db(self) -> None:
        with self._get_connection() as conn:
            conn.execute(
                """
                CREATE TABLE IF NOT EXISTS character_memories (
                    id TEXT PRIMARY KEY,
                    character_id TEXT NOT NULL,
                    user_id TEXT NOT NULL,
                    session_id TEXT,
                    content TEXT NOT NULL,
                    category TEXT NOT NULL,
                    importance REAL NOT NULL,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                );
                """
            )
            conn.execute(
                """
                CREATE INDEX IF NOT EXISTS idx_memories_char_user
                ON character_memories (character_id, user_id, importance DESC);
                """
            )
            conn.commit()

    def get_memories(
        self, character_id: str, user_id: str = "default_user", limit: int = 10
    ) -> list[CharacterMemory]:
        with self._get_connection() as conn:
            cursor = conn.execute(
                """
                SELECT id, character_id, user_id, session_id, content, category, importance, created_at, updated_at
                FROM character_memories
                WHERE character_id = ? AND user_id = ?
                ORDER BY importance DESC, created_at DESC
                LIMIT ?;
                """,
                (character_id, user_id, limit),
            )
            rows = cursor.fetchall()
            return [
                CharacterMemory(
                    id=row["id"],
                    character_id=row["character_id"],
                    user_id=row["user_id"],
                    session_id=row["session_id"],
                    content=row["content"],
                    category=row["category"],
                    importance=row["importance"],
                    created_at=str(row["created_at"]),
                    updated_at=str(row["updated_at"]),
                )
                for row in rows
            ]

    def add_memory(self, memory: CharacterMemory) -> CharacterMemory:
        with self._get_connection() as conn:
            now = datetime.now(timezone.utc).isoformat()
            mem_id = memory.id or str(uuid.uuid4())
            conn.execute(
                """
                INSERT OR REPLACE INTO character_memories
                (id, character_id, user_id, session_id, content, category, importance, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?);
                """,
                (
                    mem_id,
                    memory.character_id,
                    memory.user_id,
                    memory.session_id,
                    memory.content,
                    memory.category,
                    memory.importance,
                    memory.created_at or now,
                    now,
                ),
            )
            conn.commit()
            memory.id = mem_id
            return memory

    def add_memories(self, memories: list[CharacterMemory]) -> list[CharacterMemory]:
        res = []
        for mem in memories:
            res.append(self.add_memory(mem))
        return res

    def delete_memory(self, memory_id: str) -> bool:
        with self._get_connection() as conn:
            cursor = conn.execute(
                "DELETE FROM character_memories WHERE id = ?;", (memory_id,)
            )
            conn.commit()
            return cursor.rowcount > 0

    def clear_memories(self, character_id: str, user_id: str = "default_user") -> int:
        with self._get_connection() as conn:
            cursor = conn.execute(
                "DELETE FROM character_memories WHERE character_id = ? AND user_id = ?;",
                (character_id, user_id),
            )
            conn.commit()
            return cursor.rowcount


class SQLiteSessionRepository(SessionRepository):
    """SQLite implementation of SessionRepository."""

    def __init__(self, db_path: str | Path | None = None) -> None:
        self.db_path = str(db_path) if db_path is not None else _get_default_db_path()
        self._init_db()

    @contextmanager
    def _get_connection(self):
        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        try:
            yield conn
        finally:
            conn.close()

    def _init_db(self) -> None:
        with self._get_connection() as conn:
            conn.execute(
                """
                CREATE TABLE IF NOT EXISTS conversation_sessions (
                    id TEXT PRIMARY KEY,
                    character_id TEXT NOT NULL,
                    user_id TEXT NOT NULL,
                    channel TEXT NOT NULL,
                    agent_id TEXT,
                    status TEXT NOT NULL,
                    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    ended_at TIMESTAMP
                );
                """
            )
            conn.commit()

    def create_session(self, session: ConversationSession) -> ConversationSession:
        with self._get_connection() as conn:
            conn.execute(
                """
                INSERT INTO conversation_sessions
                (id, character_id, user_id, channel, agent_id, status, started_at, ended_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?);
                """,
                (
                    session.id,
                    session.character_id,
                    session.user_id,
                    session.channel,
                    session.agent_id,
                    session.status,
                    session.started_at,
                    session.ended_at,
                ),
            )
            conn.commit()
            return session

    def get_session(self, session_id: str) -> ConversationSession | None:
        with self._get_connection() as conn:
            cursor = conn.execute(
                "SELECT * FROM conversation_sessions WHERE id = ?;", (session_id,)
            )
            row = cursor.fetchone()
            if not row:
                return None
            return ConversationSession(
                id=row["id"],
                character_id=row["character_id"],
                user_id=row["user_id"],
                channel=row["channel"],
                agent_id=row["agent_id"],
                status=row["status"],
                started_at=str(row["started_at"]),
                ended_at=str(row["ended_at"]) if row["ended_at"] else None,
            )

    def end_session(
        self, session_id: str, ended_at: str | None = None
    ) -> ConversationSession | None:
        now = ended_at or datetime.now(timezone.utc).isoformat()
        with self._get_connection() as conn:
            conn.execute(
                """
                UPDATE conversation_sessions
                SET status = ?, ended_at = ?
                WHERE id = ?;
                """,
                (SessionStatus.ENDED.value, now, session_id),
            )
            conn.commit()
        return self.get_session(session_id)


class SQLiteRelationshipRepository(RelationshipRepository):
    """SQLite implementation of RelationshipRepository."""

    def __init__(self, db_path: str | Path | None = None) -> None:
        self.db_path = str(db_path) if db_path is not None else _get_default_db_path()
        self._init_db()

    @contextmanager
    def _get_connection(self):
        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        try:
            yield conn
        finally:
            conn.close()

    def _init_db(self) -> None:
        with self._get_connection() as conn:
            conn.execute(
                """
                CREATE TABLE IF NOT EXISTS character_relationships (
                    character_id TEXT NOT NULL,
                    user_id TEXT NOT NULL,
                    relationship_score REAL NOT NULL,
                    total_sessions INTEGER NOT NULL,
                    last_session_at TIMESTAMP,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    PRIMARY KEY (character_id, user_id)
                );
                """
            )
            conn.commit()

    def get_relationship(
        self, character_id: str, user_id: str = "default_user"
    ) -> CharacterRelationship:
        with self._get_connection() as conn:
            cursor = conn.execute(
                """
                SELECT character_id, user_id, relationship_score, total_sessions, last_session_at, created_at, updated_at
                FROM character_relationships
                WHERE character_id = ? AND user_id = ?;
                """,
                (character_id, user_id),
            )
            row = cursor.fetchone()
            if row:
                return CharacterRelationship(
                    character_id=row["character_id"],
                    user_id=row["user_id"],
                    relationship_score=row["relationship_score"],
                    total_sessions=row["total_sessions"],
                    last_session_at=str(row["last_session_at"])
                    if row["last_session_at"]
                    else None,
                    created_at=str(row["created_at"]),
                    updated_at=str(row["updated_at"]),
                )
            # Default new relationship
            return CharacterRelationship(
                character_id=character_id,
                user_id=user_id,
                relationship_score=0.5,
                total_sessions=0,
            )

    def update_relationship(
        self,
        character_id: str,
        user_id: str = "default_user",
        relationship_score: float | None = None,
        increment_sessions: bool = True,
        last_session_at: str | None = None,
    ) -> CharacterRelationship:
        now = last_session_at or datetime.now(timezone.utc).isoformat()
        current = self.get_relationship(character_id, user_id)
        new_total = (
            current.total_sessions + 1 if increment_sessions else current.total_sessions
        )
        if relationship_score is not None:
            new_score = max(0.0, min(1.0, relationship_score))
        else:
            # Gradual positive affinity (+0.02) per completed conversation, up to 1.0
            new_score = min(1.0, round(current.relationship_score + 0.02, 3))

        with self._get_connection() as conn:
            conn.execute(
                """
                INSERT INTO character_relationships
                (character_id, user_id, relationship_score, total_sessions, last_session_at, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                ON CONFLICT(character_id, user_id) DO UPDATE SET
                    relationship_score = excluded.relationship_score,
                    total_sessions = excluded.total_sessions,
                    last_session_at = excluded.last_session_at,
                    updated_at = excluded.updated_at;
                """,
                (
                    character_id,
                    user_id,
                    new_score,
                    new_total,
                    now,
                    current.created_at,
                    now,
                ),
            )
            conn.commit()

        return self.get_relationship(character_id, user_id)


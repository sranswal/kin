import json
import os
import sqlite3
from contextlib import contextmanager
from pathlib import Path

from app.models.character import KinCharacter
from app.models.demo_character import raj
from app.repositories.base import CharacterRepository


class SQLiteCharacterRepository(CharacterRepository):
    """SQLite implementation of CharacterRepository."""

    def __init__(self, db_path: str | Path | None = None) -> None:
        if db_path is None:
            # Default to backend/data/kin.db
            base_dir = Path(__file__).resolve().parent.parent.parent
            data_dir = base_dir / "data"
            data_dir.mkdir(parents=True, exist_ok=True)
            db_path = data_dir / "kin.db"

        self.db_path = str(db_path)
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

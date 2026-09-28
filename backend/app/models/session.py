from datetime import datetime, timezone
from enum import Enum
from pydantic import BaseModel, Field


class SessionStatus(str, Enum):
    ACTIVE = "active"
    ENDED = "ended"
    FAILED = "failed"


class ConversationSession(BaseModel):
    id: str
    character_id: str
    user_id: str = "default_user"
    channel: str
    agent_id: str | None = None
    status: str = SessionStatus.ACTIVE.value
    started_at: str = Field(
        default_factory=lambda: datetime.now(timezone.utc).isoformat()
    )
    ended_at: str | None = None


class CharacterRelationship(BaseModel):
    character_id: str
    user_id: str = "default_user"
    relationship_score: float = Field(default=0.5, ge=0.0, le=1.0)
    total_sessions: int = 0
    last_session_at: str | None = None
    created_at: str = Field(
        default_factory=lambda: datetime.now(timezone.utc).isoformat()
    )
    updated_at: str = Field(
        default_factory=lambda: datetime.now(timezone.utc).isoformat()
    )


class TranscriptTurn(BaseModel):
    role: str = Field(description="Role in dialogue: 'user' or 'assistant'")
    text: str = Field(description="Dialogue turn content")


class EndSessionRequest(BaseModel):
    transcript: list[TranscriptTurn] = Field(default_factory=list)
    notes: str | None = None


class EndSessionResponse(BaseModel):
    session_id: str
    status: str
    memories_extracted: int
    relationship_updated: bool

import logging
import os
from google import genai
from google.genai import types

from app.models.character import KinCharacter
from app.models.memory import ExtractedMemory, MemoryExtractionResult
from app.models.session import TranscriptTurn

logger = logging.getLogger(__name__)


class MemoryExtractor:
    """Extracts persistent, high-value memories from a conversation transcript."""

    def __init__(self, api_key: str | None = None) -> None:
        self.api_key = api_key or os.getenv("GEMINI_API_KEY")
        if self.api_key:
            self.client = genai.Client(api_key=self.api_key)
        else:
            self.client = None

    async def extract_memories(
        self,
        transcript: list[TranscriptTurn],
        character: KinCharacter,
    ) -> list[ExtractedMemory]:
        """Extracts durable memories from transcript turns."""
        if not transcript or len(transcript) == 0:
            return []

        # Filter out empty turns
        valid_turns = [
            turn for turn in transcript if turn.text and turn.text.strip()
        ]
        if not valid_turns:
            return []

        if not self.client:
            logger.warning(
                "GEMINI_API_KEY not configured. Skipping memory extraction."
            )
            return []

        formatted_dialogue = []
        for turn in valid_turns:
            speaker = (
                "User"
                if turn.role.lower() == "user"
                else character.name
            )
            formatted_dialogue.append(f"{speaker}: {turn.text.strip()}")

        dialogue_text = "\n".join(formatted_dialogue)

        prompt = f"""
You are the Memory Extraction Engine for KIN.

Review the conversation between the user and character '{character.name}'.
Extract durable, meaningful memories about the user and their relationship with {character.name}.

DO NOT extract:
- Trivial small talk, conversational filler, greetings, or goodbyes (e.g., "hi", "how are you", "see you").
- Temporary communication meta-chatter.
- Generic character lines.

DO extract:
- Facts about the user (e.g. profession, family, pets, hometown, current projects).
- User preferences (e.g. food tastes, hobbies, dislikes).
- Important events, interviews, trips, or deadlines.
- Promises, commitments, or future plans made by either the user or {character.name}.
- Relationship milestones or meaningful shared experiences.

Each memory statement must:
- Be written concisely as a durable third-person note about the user (e.g. "User has an interview at Thales next week").
- Have an appropriate category: 'fact', 'preference', 'event', 'promise', 'conflict', 'shared_experience', or 'relationship'.
- Have an importance score between 0.1 and 1.0 (with major life events/commitments >= 0.8).

If nothing memorable or meaningful was shared, return an empty list.

Conversation Transcript:
{dialogue_text}
"""

        try:
            response = await self.client.aio.models.generate_content(
                model="gemini-3.5-flash-lite",
                contents=prompt,
                config=types.GenerateContentConfig(
                    response_mime_type="application/json",
                    response_schema=MemoryExtractionResult,
                    temperature=0.2,
                ),
            )

            if response.parsed and isinstance(
                response.parsed, MemoryExtractionResult
            ):
                return response.parsed.memories
            return []
        except Exception as exc:
            logger.error("Failed to extract memories via Gemini: %s", exc)
            return []

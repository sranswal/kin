import logging
import os

from agora_agent.agentkit.agent import Agent
from agora_agent.agentkit.vendors import GeminiLive
from agora_agent.types.mllm_turn_detection import MllmTurnDetection
from agora_agent.types.mllm_turn_detection_agora_vad_config import (
    MllmTurnDetectionAgoraVadConfig,
)

from app.agents.runtime_prompt import build_character_system_prompt
from app.models.character import KinCharacter
from app.services.agora import AgoraService

logger = logging.getLogger(__name__)


class RuntimeAgent:
    """Runs a KIN character through Agora Conversational AI."""

    def __init__(self) -> None:
        self.agora = AgoraService()

        gemini_api_key = os.getenv("GEMINI_API_KEY")

        if not gemini_api_key:
            raise RuntimeError("GEMINI_API_KEY is not configured.")

        self.gemini_api_key = gemini_api_key

    def start(
        self,
        character: KinCharacter,
        channel: str,
        remote_uid: str = "1001",
    ) -> str:
        system_prompt = build_character_system_prompt(character)
        greeting = f"Hello! I am {character.name}."

        turn_detection = MllmTurnDetection(
            mode="agora_vad",
            agora_vad_config=MllmTurnDetectionAgoraVadConfig(
                interrupt_duration_ms=160,
                prefix_padding_ms=800,
                silence_duration_ms=640,
                threshold=0.5,
            ),
        )

        logger.info(
            "RuntimeAgent starting session for character '%s' in channel '%s' with turn_detection mode='%s'",
            character.name,
            channel,
            turn_detection.mode,
        )

        gemini_live = GeminiLive(
            api_key=self.gemini_api_key,
            model="models/gemini-3.8-live",
            instructions=system_prompt,
            voice="Puck",
            language_codes=["en-US"],
            affective_dialog=False,
            proactive_audio=False,
            transcribe_agent=True,
            transcribe_user=True,
            greeting_message=greeting,
            input_modalities=["audio"],
            output_modalities=["audio"],
            turn_detection=turn_detection,
        )

        agent = (
            Agent(
                self.agora.client,
                greeting=greeting,
            )
            .with_mllm(gemini_live)
        )

        session = agent.create_session(
            channel=channel,
            agent_uid="0",
            remote_uids=[remote_uid],
            name=f"kin-{character.id}-{channel}",
            idle_timeout=120,
            debug=True,
        )

        return session.start()
import os

from agora_agent.agentkit.agent import Agent
from agora_agent.agentkit.vendors import GeminiLive

from app.agents.runtime_prompt import build_character_system_prompt
from app.models.character import KinCharacter
from app.services.agora import AgoraService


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

        gemini_live = GeminiLive(
            api_key=self.gemini_api_key,
            model="models/gemini-3.8-live",
            instructions=system_prompt,
            voice="Puck",
            language_codes=["en-US"],
            affective_dialog=True,
            proactive_audio=True,
            transcribe_agent=True,
            transcribe_user=True,
            greeting_message=greeting,
            input_modalities=["audio"],
            output_modalities=["audio"],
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
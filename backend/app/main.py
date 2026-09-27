import base64
import os
import uuid
import httpx

from dotenv import load_dotenv
from fastapi import Depends, FastAPI, File, HTTPException, UploadFile, status
from fastapi.responses import Response
from pydantic import BaseModel, Field

from app.agents.creator import CreatorAgent
from app.agents.runtime import RuntimeAgent
from app.dependencies import get_character_repository
from app.services.speech import (
    SpeechProvider,
    get_speech_provider,
    resolve_audio_mime_type,
)
from app.models.character import (
    CharacterExtractionRequest,
    KinCharacter,
)
from app.repositories.base import CharacterRepository
from app.services.agora_token import AgoraTokenService

load_dotenv()

app = FastAPI(
    title="KIN API",
    description="Backend for KIN voice-first AI characters.",
    version="0.3.0",
)


class RuntimeSessionRequest(BaseModel):
    character_id: str = Field(..., description="ID of the character to start call with")


class RuntimeSessionResponse(BaseModel):
    status: str
    agent_id: str
    character_id: str
    character_name: str
    channel: str
    uid: int
    rtc_token: str
    app_id: str


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "service": "kin-api",
    }


# Character CRUD Endpoints


@app.get("/characters", response_model=list[KinCharacter])
async def list_characters(
    repo: CharacterRepository = Depends(get_character_repository),
):
    return repo.list()


@app.post("/characters", response_model=KinCharacter, status_code=status.HTTP_201_CREATED)
async def create_character(
    character: KinCharacter,
    repo: CharacterRepository = Depends(get_character_repository),
):
    try:
        return repo.create(character)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=str(exc),
        ) from exc


@app.get("/characters/{character_id}", response_model=KinCharacter)
async def get_character(
    character_id: str,
    repo: CharacterRepository = Depends(get_character_repository),
):
    character = repo.get(character_id)
    if not character:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Character '{character_id}' not found.",
        )
    return character


@app.put("/characters/{character_id}", response_model=KinCharacter)
async def update_character(
    character_id: str,
    character: KinCharacter,
    repo: CharacterRepository = Depends(get_character_repository),
):
    if character.id != character_id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Payload character ID does not match URL path.",
        )
    try:
        return repo.update(character)
    except KeyError as exc:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Character '{character_id}' not found.",
        ) from exc


@app.delete("/characters/{character_id}")
async def delete_character(
    character_id: str,
    repo: CharacterRepository = Depends(get_character_repository),
):
    deleted = repo.delete(character_id)
    if not deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Character '{character_id}' not found.",
        )
    return {
        "status": "deleted",
        "character_id": character_id,
    }


@app.post("/characters/extract", response_model=KinCharacter)
async def extract_character(
    request: CharacterExtractionRequest,
):
    try:
        agent = CreatorAgent()
        return await agent.create_character(request.description)

    except Exception as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Character creation failed: {exc}",
        ) from exc


class SpeechTranscriptionResponse(BaseModel):
    transcript: str


@app.post("/speech/transcribe", response_model=SpeechTranscriptionResponse)
async def transcribe_speech(
    file: UploadFile = File(...),
    speech_provider: SpeechProvider = Depends(get_speech_provider),
):
    try:
        content = await file.read()
        if not content:
            return SpeechTranscriptionResponse(transcript="")
        mime_type = resolve_audio_mime_type(file.content_type, file.filename)
        transcript = await speech_provider.transcribe(content, mime_type=mime_type)
        return SpeechTranscriptionResponse(transcript=transcript)
    except Exception as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Speech transcription failed: {exc}",
        ) from exc


# Runtime Endpoints


@app.post("/runtime/session", response_model=RuntimeSessionResponse)
async def create_runtime_session(
    request: RuntimeSessionRequest,
    repo: CharacterRepository = Depends(get_character_repository),
):
    character = repo.get(request.character_id)
    if not character:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Character '{request.character_id}' not found.",
        )

    try:
        runtime = RuntimeAgent()
        session_id = uuid.uuid4().hex[:10]
        # Clean channel name using character id slug
        channel_slug = "".join(c for c in character.id if c.isalnum() or c == "-")[:12]
        channel = f"kin-{channel_slug}-{session_id}"
        remote_uid = "1001"

        agent_id = runtime.start(
            character=character,
            channel=channel,
            remote_uid=remote_uid,
        )

        token_service = AgoraTokenService()
        rtc_token = token_service.generate_rtc_token(
            channel=channel,
            uid=int(remote_uid),
        )

        return RuntimeSessionResponse(
            status="started",
            agent_id=agent_id,
            character_id=character.id,
            character_name=character.name,
            channel=channel,
            uid=int(remote_uid),
            rtc_token=rtc_token,
            app_id=os.getenv("AGORA_APP_ID", ""),
        )

    except Exception as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Runtime session failed: {exc}",
        ) from exc


# Debug Endpoints


@app.post("/debug/tts")
async def debug_tts():
    api_key = os.getenv("SARVAM_API_KEY")

    if not api_key:
        raise HTTPException(
            status_code=500,
            detail="SARVAM_API_KEY is not configured",
        )

    payload = {
        "text": "Hello, this is a test of the speech system.",
        "language_code": "en-IN",
        "speaker": "shubh",
        "model": "bulbul:v3",
        "speech_sample_rate": 24000,
        "output_audio_codec": "wav",
    }

    async with httpx.AsyncClient(timeout=30) as client:
        response = await client.post(
            "https://api.sarvam.ai/text-to-speech",
            headers={
                "api-subscription-key": api_key,
                "Content-Type": "application/json",
            },
            json=payload,
        )

    if response.status_code != 200:
        raise HTTPException(
            status_code=response.status_code,
            detail=response.text,
        )

    result = response.json()
    audios = result.get("audios")

    if not audios:
        raise HTTPException(
            status_code=500,
            detail="Sarvam returned no audio",
        )

    audio_bytes = base64.b64decode(audios[0])

    return Response(
        content=audio_bytes,
        media_type="audio/wav",
        headers={
            "X-Sarvam-Request-ID": result.get("request_id", ""),
        },
    )


@app.get("/debug/config")
async def debug_config():
    return {
        "gemini_configured": bool(os.getenv("GEMINI_API_KEY")),
        "sarvam_configured": bool(os.getenv("SARVAM_API_KEY")),
        "agora_configured": bool(
            os.getenv("AGORA_APP_ID")
            and os.getenv("AGORA_APP_CERTIFICATE")
        ),
    }
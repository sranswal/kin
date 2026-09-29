# KIN Technical Architecture

## 1. System Overview

KIN is a voice-first platform for creating persistent AI characters with distinct personalities, memories, emotional states, relationships, and real-time conversational capabilities.

```mermaid
flowchart TD
    subgraph Client["Flutter Client (Android / iOS / Web / Desktop)"]
        UI["UI Screens & Design System\n(KinBrand / Home / Studio / Call / Creation)"]
        CSM["CallSessionManager\n(Global State / Minimized Capsule)"]
        AgoraEngine["Agora RTC Engine\n(Realtime Low-Latency Audio)"]
        RecService["AudioRecorderService\n(Voice Creation Recording)"]
    end

    subgraph Backend["FastAPI Backend Service"]
        API["FastAPI Routes\n(/characters, /runtime, /speech, /health)"]
        CA["CreatorAgent\n(Structured Persona Synthesis)"]
        RA["RuntimeAgent\n(Prompt Generation & Agent Dispatch)"]
        EE["EmotionEngine\n(5-State Transition & Momentum)"]
        ME["MemoryExtractor\n(Fact & Relationship Delta Extraction)"]
        TokenSvc["AgoraTokenService\n(RTC Token Builder)"]
        AgoraSvc["AgoraService\n(Cloud Agents REST Client)"]
        SpeechSvc["GeminiSpeechProvider\n(Audio Transcription)"]
    end

    subgraph Persistence["Storage Layer (SQLite)"]
        DB[(SQLite kin.db)]
        T_Char["characters\n(Metadata, Persona, State, Soft-Delete)"]
        T_Mem["character_memories\n(Persistent Category Memories)"]
        T_Rel["character_relationships\n(5D Score, Trust, Affection, Tension)"]
        T_Sess["conversation_sessions\n(Active / Ended Sessions)"]
    end

    subgraph External["External Cloud AI Infrastructure"]
        Gemini["Google Gemini 2.0 Flash / Live\n(LLM & Native Audio Generation)"]
        AgoraCloud["Agora Cloud Agents & RTC SD-RTN\n(Global Low-Latency Audio Streaming)"]
    end

    UI --> CSM
    UI --> RecService
    CSM --> AgoraEngine
    AgoraEngine <===>|"Bidirectional Audio (RTC)"| AgoraCloud
    RecService -->|"Multipart Audio"| API

    CSM -->|"Session & Call Control"| API
    API --> CA
    API --> RA
    API --> EE
    API --> ME
    API --> TokenSvc
    API --> AgoraSvc
    API --> SpeechSvc

    CA --> Gemini
    RA --> Gemini
    ME --> Gemini
    EE --> Gemini
    SpeechSvc --> Gemini
    AgoraSvc --> AgoraCloud
    AgoraCloud <===> Gemini

    API --> DB
    DB --- T_Char
    DB --- T_Mem
    DB --- T_Rel
    DB --- T_Sess
```

---

## 2. Core Architectural Principles

1. **Decoupled Intelligence and Communication**:
   - **Agora RTC** provides the transport layer, low-latency audio transmission, and conversational cloud agent session management.
   - **Google Gemini** provides language comprehension, voice persona synthesis, memory extraction, real-time emotion detection, and runtime prompt execution.
2. **Persistence vs. Runtime State Separation**:
   - *Character Definition* (static identity, backstory, knowledge boundaries, voice profile) is immutable during a call.
   - *Character Runtime State* (emotion, intensity, 5D relationship shifts, and active session status) evolves dynamically and is persisted upon turn and session completion.
3. **Selective Memory Extraction**:
   - KIN does not dump unbounded chat logs into future prompts. Instead, conversations are analyzed asynchronously at session end to extract high-value memories (facts, preferences, shared experiences, promises, and conflicts) alongside relationship shifts.
4. **Single Active Call Enforcement**:
   - Global singleton `CallSessionManager` guarantees exactly one call session is active at any time, supporting background minimization, global capsule persistence, and switching safeguards.
5. **Human Persona Boundaries**:
   - Characters adhere to strict knowledge boundaries dictated by their defined profession and backstory, preventing them from behaving like generic encyclopedic AI chatbots.

---

## 3. Component Details & Lifecycles

### 3.1 Character Creation Lifecycle

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant Flutter as Flutter Client
    participant API as FastAPI Backend
    participant Gemini as Google Gemini
    participant DB as SQLite DB

    User->>Flutter: Speaks persona description ("Raj, sarcastic Indian roommate...")
    Flutter->>API: POST /speech/transcribe (Audio Bytes)
    API->>Gemini: Transcribe speech audio
    Gemini-->>API: Returns transcript string
    API-->>Flutter: Returns transcript
    Flutter->>API: POST /characters/extract (description text)
    API->>Gemini: Structured character extraction prompt
    Gemini-->>API: JSON: identity, traits, backstory, voice, boundaries
    API->>DB: INSERT INTO characters (JSON data)
    API-->>Flutter: Returns KinCharacter
    Flutter->>User: Navigates to Character Studio
```

### 3.2 Real-Time Voice Call Lifecycle

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as KinCallPage / CSM
    participant Backend as FastAPI Backend
    participant AgoraCloud as Agora Cloud Agents
    participant AgoraRTC as Agora RTC Engine

    User->>App: Taps "Talk" / Call Button
    App->>Backend: POST /runtime/session (character_id, user_id)
    Backend->>Backend: Load character, memories, 5D relationship
    Backend->>Backend: Build system prompt with boundaries & Hinglish rules
    Backend->>AgoraCloud: Start Agent (Channel, Gemini Live LLM/Voice config)
    AgoraCloud-->>Backend: Returns agent_id
    Backend->>Backend: Generate Agora RTC Token for remote_uid 1001
    Backend->>Backend: INSERT INTO conversation_sessions (status='active')
    Backend-->>App: Returns session_id, channel, rtc_token, app_id
    App->>AgoraRTC: joinChannel(channel, rtc_token, uid=1001)
    AgoraRTC-->>App: onJoinChannelSuccess
    App->>App: Play connected sound chime
    Note over User,AgoraCloud: Real-time bidirectional voice conversation
    User->>App: Minimizes or Ends Call
```

### 3.3 Session Completion, Memory & Relationship Lifecycle

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as KinCallPage
    participant Backend as FastAPI Backend
    participant AgoraCloud as Agora Cloud Agents
    participant Extractor as MemoryExtractor
    participant DB as SQLite DB

    User->>App: Taps "End Call"
    App->>Backend: POST /runtime/session/{session_id}/end (transcript)
    alt Client transcript turns provided
        Backend->>Backend: Use client turns
    else Client transcript empty
        Backend->>AgoraCloud: Query get_history(appid, agent_id) fallback
        AgoraCloud-->>Backend: Agent dialogue turns
    end
    Backend->>DB: UPDATE conversation_sessions SET status='ended'
    Backend->>Extractor: extract_session_data(turns, character, relationship)
    Extractor-->>Backend: ExtractedMemories[] + RelationshipDelta
    Backend->>DB: INSERT INTO character_memories
    Backend->>DB: UPDATE character_relationships (trust, familiarity, affection, respect, tension)
    Backend->>DB: UPDATE characters SET state (current_emotion, intensity)
    Backend-->>App: Returns EndSessionResponse
    App->>User: Updates Character Studio with evolved relationship & memories
```

---

## 4. 5-Dimensional Relationship System

Rather than a single arbitrary score, KIN models interpersonal dynamics across 5 psychological axes:

| Dimension | Default | Range | Description |
|---|---|---|---|
| **Trust** | 20 | 0–100 | Faith in the user's honesty, reliability, and confidentiality. Decreases if caught lying. |
| **Familiarity**| 10 | 0–100 | Shared comfort and depth of history. Increases naturally with conversations. |
| **Affection** | 15 | 0–100 | Warmth, fondness, and emotional affinity. Influenced by humor and kindness. |
| **Respect** | 30 | 0–100 | Admiration for intellect, work ethic, or boundary-keeping. |
| **Tension** | 0 | 0–100 | Friction, annoyance, suspicion, or unresolved conflict. |

### Connection Levels
- **Tense / Strained**: Tension $\ge 50$.
- **Close Connection**: Familiarity $\ge 70$.
- **Comfortable**: Familiarity $\ge 40$.
- **Getting Familiar**: Familiarity $\ge 20$ or sessions $\ge 1$.
- **New Acquaintance**: Default starting baseline.

---

## 5. Emotion Engine & Dynamic Avatar Reactions

The character runtime detects 6 primary emotional states:
1. `neutral`
2. `happy`
3. `amused`
4. `sad`
5. `defensive`
6. `excited`

### Momentum & Decay
- Emotion transitions consider the character's baseline personality (e.g. `emotional_volatility`, `humor`), relationship tension, and the conversational context.
- Repeated triggers increase `intensity` (0.0 to 1.0); absent reinforcement, emotions decay towards `neutral`.
- The Flutter client dynamically adjusts avatar rings, glow colors, and status badges in real-time according to detected emotions.

---

## 6. Soft Delete & Bin Architecture

Characters adhere to a strict lifecycle:
```text
Active Character
       ↓ (Delete)
Soft Deleted (deleted_at = timestamp)
       ↓
Appears in Bin (Excluded from Active lists / calls blocked)
       ↓
Restore (deleted_at = null)  OR  Permanent Delete (Cascades memories, relationships, sessions)
```

- **Active Call Deletion Protection**: Characters actively in a call cannot be moved to the Bin until the call is terminated.
- **Bin Call Rejection**: Initiating a call with a binned character returns HTTP 400 Bad Request, requiring restoration before contact.
- **Seeded Character Uniformity**: Built-in demonstration characters (e.g. Raj) follow the exact same soft-delete and purge lifecycle as user-created characters.

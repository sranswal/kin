# KIN

> *"Imagine them. Bring them to life."*

**KIN** is a voice-first platform for creating persistent AI characters that users can have natural, real-time voice conversations with.

KIN is not a generic AI chatbot with an avatar. Characters created on KIN maintain persistent identities, form evolving multi-dimensional relationships, retain selective personal memories across conversations, react dynamically with emotional states, and communicate through ultra-low-latency bidirectional audio.

---

## The Core Product Experience

```text
Imagine  ──►  Create  ──►  Meet  ──►  Remember  ──►  Evolve
```

1. **Imagine**: Conceive a distinct persona—their backstory, profession, quirks, secrets, voice timbre, and boundaries.
2. **Create**: Describe them naturally using your voice. No rigid surveys or lengthy multi-page forms.
3. **Meet**: Connect over a real-time, bidirectional voice call with natural turn-taking, interruptibility, and expressive avatar presence.
4. **Remember**: Characters retain what matters—facts, preferences, promises, conflicts, and shared milestones—rather than dumping raw transcripts.
5. **Evolve**: Interpersonal dynamics develop over time across Trust, Familiarity, Affection, Respect, and Tension.

---

## Demonstration Persona: Raj

KIN includes **Raj** as its initial demonstration persona:
- **Role**: Sarcastic, overconfident Indian roommate.
- **Traits**: Believes he is a Michelin-level chef, steals your food, rarely admits fault, and seamlessly switches between casual Indian English and colloquial Hindi ("Bhai", "yaar").
- **Architecture Note**: Raj is demonstration data only. The platform architecture contains zero Raj-specific business logic and natively supports arbitrary characters. Raj can be edited, soft-deleted, or permanently purged just like any user-created persona.

---

## Core Features

- 🎙️ **Voice-First Character Creation**: Create complete character profiles by speaking naturally; audio is transcribed via Gemini and structured into personality, voice, behavioral boundaries, and secrets.
- ⚡ **Real-Time Voice Calls**: Ultra-low-latency bidirectional streaming powered by **Agora RTC** and **Google Gemini Live**.
- 🧠 **Persistent Episodic Memory**: Intelligently extracts and categorizes facts, preferences, promises, conflicts, and shared experiences after each call.
- ❤️ **5-Dimensional Relationship Dynamics**: Tracks **Trust**, **Familiarity**, **Affection**, **Respect**, and **Tension** (0–100) with milestone unlocking and connection levels (`New Acquaintance`, `Getting Familiar`, `Comfortable`, `Close Connection`, `Tense / Strained`).
- 🎭 **Emotion Engine & Reactive Avatar**: Tracks real-time emotional states (`neutral`, `happy`, `amused`, `sad`, `defensive`, `excited`) with momentum, decay, and dynamic visual avatar reaction rings.
- 🌐 **Multilingual & Hinglish Runtime**: Conversational language switching without breaking character identity or boundaries.
- 📞 **Global Call Architecture**: Single active call invariant with background minimization, global bottom capsule, call switching protection, and call transition chimes.
- 🗑️ **Soft Delete & Bin System**: Complete character lifecycle (`Active` $\rightarrow$ `Bin` $\rightarrow$ `Restore` or `Permanent Delete`) with active call protection and cascading cleanup.
- 🎨 **Unified Cinematic Design System**: Deep midnight canvas (`#08080A`), warm seashell typography (`#FFF5EE`), vibrant coral-to-violet gradient accents, vector brand geometry with zero white-box artifacts, and verified zero-overflow responsiveness across 320px–412px viewports.

---

## High-Level Architecture

```mermaid
flowchart LR
    subgraph Client["Flutter Client"]
        UI["UI Screens\n(Studio / Call / Home)"]
        CSM["CallSessionManager\n(Global State / Capsule)"]
        AgoraEngine["Agora RTC Engine"]
    end

    subgraph Backend["FastAPI Backend"]
        API["REST Endpoints"]
        Agents["Creator & Runtime Agents"]
        Engines["Memory & Emotion Engines"]
        DB[(SQLite kin.db)]
    end

    subgraph External["Cloud AI Services"]
        AgoraCloud["Agora Cloud Agents"]
        Gemini["Google Gemini Live / Flash"]
    end

    UI --> CSM
    CSM --> AgoraEngine
    AgoraEngine <===>|"Low-Latency Audio"| AgoraCloud
    CSM -->|"Session Lifecycle"| API
    API --> Agents
    API --> Engines
    API --> DB
    Agents --> Gemini
    Engines --> Gemini
    AgoraCloud <===> Gemini
```

For comprehensive component breakdowns, state machine lifecycles, and data flow diagrams, see [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Mobile / Desktop Client** | Flutter 3.47 (Dart 3.13), Google Fonts, Permission Handler, AudioPlayers, Record |
| **Realtime Audio Transport** | Agora RTC Engine Flutter SDK (`agora_rtc_engine: ^6.6.4`) |
| **Backend Service** | Python 3.13, FastAPI, Uvicorn, Pydantic v2 |
| **Intelligence & Voice** | Google Gemini 2.0 Flash / Live API (`google-genai`), Agora Cloud Agents (`agora-agents`) |
| **Token Generation** | `agora-token-builder` |
| **Database & Persistence** | SQLite3 (`backend/data/kin.db`) with automatic schema migration |
| **Testing Frameworks** | `flutter_test` (62 tests), `pytest` + `pytest-asyncio` (70 tests) |

---

## Repository Structure

```text
kin_product/
├── README.md                      # Project overview & quickstart
├── LICENSE                        # MIT License (© 2026 Shubham Singh Ranswal)
├── SECURITY.md                    # Security policy & disclosure guidelines
├── CONTRIBUTING.md                # Development standards & PR guidelines
├── .env.example                   # Environment configuration template
├── pubspec.yaml                   # Flutter dependencies & asset declarations
│
├── docs/                          # Authoritative technical documentation
│   ├── ARCHITECTURE.md            # In-depth system design & Mermaid diagrams
│   ├── DEVELOPMENT.md             # Developer setup, commands & testing guide
│   ├── DATABASE.md                # SQLite schema, tables & cascading rules
│   ├── images/                    # UI screenshots & visual references
│   └── videos/                    # Product walkthrough recordings
│
├── lib/                           # Flutter application source code
│   ├── main.dart                  # Application entry point & onboarding gate
│   ├── app.dart                   # KinApp MaterialApp & KinHomePage
│   ├── core/
│   │   ├── config/                # AppConfig & dynamic backend resolution
│   │   ├── services/              # PermissionService & PreferencesService
│   │   └── theme/                 # KinBrand design system & vector KinSymbol
│   ├── features/
│   │   ├── about/                 # About KIN brand story & pillars
│   │   ├── call/                  # KinCallPage, CallSessionManager, MinimizedCallBanner
│   │   ├── character/             # CharacterApi, BinPage
│   │   ├── character_creation/    # CharacterCreationPage, CharacterPreviewPage
│   │   ├── onboarding/            # 3-Step first-launch onboarding tour
│   │   └── settings/              # SettingsPage, audio switches, permission tests
│   └── models/                    # KinCharacter, Personality, Behavior, Voice models
│
├── backend/                       # FastAPI backend service
│   ├── requirements.txt           # Python package dependencies
│   ├── .env.example               # Backend environment variables
│   ├── data/
│   │   └── kin.db                 # SQLite database (characters, memories, sessions)
│   ├── app/
│   │   ├── main.py                # FastAPI endpoints & route definitions
│   │   ├── dependencies.py        # Dependency injection for repositories
│   │   ├── agents/                # CreatorAgent, RuntimeAgent, Prompt builders
│   │   ├── models/                # Character, Session, Memory, Emotion Pydantic models
│   │   ├── repositories/          # SQLite repository implementations
│   │   └── services/              # AgoraService, TokenService, EmotionEngine, Speech
│   └── tests/                     # Pytest suite (70 tests)
│
├── assets/                        # Branded application assets
│   ├── images/                    # Vector symbols, icons, wordmarks, banners
│   └── sounds/                    # Audio chimes (connecting, connected, ended)
│
└── test/                          # Flutter unit & widget test suite (62 tests)
```

---

## Quickstart & Local Development

### 1. Backend Setup

```bash
cd backend
python -m venv .venv

# Activate virtual environment
# Windows (PowerShell):
.venv\Scripts\Activate.ps1
# macOS / Linux:
source .venv/bin/activate

pip install -r requirements.txt
cp .env.example .env
```

Configure `backend/.env` with your API credentials:
```dotenv
GEMINI_API_KEY=your_gemini_api_key_here
AGORA_APP_ID=your_agora_app_id_here
AGORA_APP_CERTIFICATE=your_agora_app_certificate_here
AGORA_CUSTOMER_ID=your_agora_customer_id_here
AGORA_CUSTOMER_SECRET=your_agora_customer_secret_here
```

Start the FastAPI server:
```bash
uvicorn app.main:app --reload --port 8000
```
Interactive API docs will be available at [http://localhost:8000/docs](http://localhost:8000/docs).

---

### 2. Flutter Client Setup

From the repository root:

```bash
flutter pub get

# Run on Chrome / Web:
flutter run -d chrome

# Run on Android Emulator (auto-routes to http://10.0.2.2:8000):
flutter run -d android

# Run on Windows Desktop:
flutter run -d windows
```

To point the Flutter client to a remote backend:
```bash
flutter run --dart-define=KIN_BACKEND_URL=https://api.yourdomain.com
```

---

## Verification & Testing

The repository maintains 100% test passing rates across both client and server:

```bash
# 1. Run Flutter static analysis (0 warnings / 0 errors)
flutter analyze

# 2. Run Flutter test suite (62 tests passing)
flutter test

# 3. Run Backend test suite (70 tests passing)
backend\.venv\Scripts\pytest backend\tests -v
```

---

## API Summary

| Endpoint | Method | Description |
|---|---|---|
| `/health` | `GET` | Service health check. |
| `/debug/config` | `GET` | Verifies whether Gemini and Agora credentials are loaded. |
| `/characters` | `GET`, `POST` | List active characters or create a new character. |
| `/characters/bin` | `GET`, `DELETE` | List soft-deleted characters or permanently empty the Bin. |
| `/characters/{id}` | `GET`, `PUT`, `DELETE` | Retrieve, update, or soft-delete a character (with active call protection). |
| `/characters/{id}/restore` | `POST` | Restore a soft-deleted character back to active status. |
| `/characters/{id}/permanent` | `DELETE` | Permanently delete a character and cascade-delete memories/sessions. |
| `/characters/extract` | `POST` | Extract a structured `KinCharacter` from natural language description. |
| `/speech/transcribe` | `POST` | Multipart audio file speech-to-text via Gemini. |
| `/runtime/session` | `POST` | Start a voice call session, launch Agora Agent, and receive RTC token. |
| `/runtime/session/{id}/end` | `POST` | Conclude call, extract durable memories, and evolve 5D relationship. |
| `/runtime/emotion/detect` | `POST` | Detect real-time emotional transitions from conversational turns. |
| `/characters/{id}/memories` | `GET`, `DELETE` | Retrieve or clear character memories. |
| `/characters/{id}/relationship` | `GET` | Retrieve 5D relationship metrics and connection level. |

---

## Documentation Links

- [System Architecture](docs/ARCHITECTURE.md): Component responsibilities, call sequence diagrams, and lifecycle state machines.
- [Database Schema](docs/DATABASE.md): SQLite tables, ER diagrams, foreign key cascades, and auto-migrations.
- [Developer Guide](docs/DEVELOPMENT.md): Detailed installation, toolchain versions, troubleshooting, and local resets.
- [Security Policy](SECURITY.md): Vulnerability reporting and credential isolation practices.
- [Contributing](CONTRIBUTING.md): Code standards and pull request guidelines.

---

## Known Limitations & Requirements

- **Real-Time Voice Calls**: Real-time conversations require valid Google Gemini API keys and Agora RTC / Cloud Agent credentials configured in `.env`.
- **Microphone Permissions**: Voice creation and audio calls require microphone hardware access granted on the client device.
- **Network Access**: Low-latency voice calls require an active internet connection to communicate with Agora SD-RTN and Google Gemini.

---

## License

MIT © 2026 Shubham Singh Ranswal. See [LICENSE](LICENSE) for details.

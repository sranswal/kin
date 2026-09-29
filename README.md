<div align="center">

  <img src="docs/images/cover_KIN.png" alt="KIN — Imagine them. Bring them to life." width="100%" />

  # KIN
  ### *Imagine them. Bring them to life.*

  **Voice-first AI characters that remember, react, and evolve.**

  <p align="center">
    <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" /></a>
    <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.13-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" /></a>
    <a href="https://www.python.org"><img src="https://img.shields.io/badge/Python-3.13-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Python" /></a>
    <a href="https://fastapi.tiangolo.com"><img src="https://img.shields.io/badge/FastAPI-0.115-009688?style=for-the-badge&logo=fastapi&logoColor=white" alt="FastAPI" /></a>
    <a href="https://www.sqlite.org"><img src="https://img.shields.io/badge/SQLite-3-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite" /></a>
    <a href="https://www.agora.io"><img src="https://img.shields.io/badge/Agora-RTC_SD--RTN-099DFD?style=for-the-badge&logo=agora&logoColor=white" alt="Agora" /></a>
    <a href="https://ai.google.dev"><img src="https://img.shields.io/badge/Google_Gemini-Live_Audio-8E75C2?style=for-the-badge&logo=google&logoColor=white" alt="Google Gemini" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue?style=for-the-badge" alt="License: MIT" /></a>
    <a href="#verification--testing"><img src="https://img.shields.io/badge/Tests-132%20Passing-brightgreen?style=for-the-badge" alt="Tests" /></a>
  </p>

</div>

---

## Table of Contents

- [What is KIN?](#what-is-kin)
- [Why KIN?](#why-kin-the-character-is-not-an-ai-assistant)
- [The Core Product Experience](#the-core-product-experience)
- [Feature Highlights](#feature-highlights)
- [Product Showcase](#product-showcase)
- [Video Demonstrations](#video-demonstrations)
- [Demonstration Persona: Raj](#demonstration-persona-raj)
- [High-Level Architecture](#high-level-architecture)
- [Conversational Runtime Flow](#conversational-runtime-flow)
- [Memory & Relationship Dynamics](#memory--relationship-dynamics)
- [Technology Stack](#technology-stack)
- [Repository Structure](#repository-structure)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Backend Setup](#1-backend-setup)
  - [Flutter Client Setup](#2-flutter-client-setup)
- [Environment Configuration](#environment-configuration)
- [Verification & Testing](#verification--testing)
- [Documentation Links](#documentation-links)
- [Built For](#built-for)
- [Roadmap](#roadmap)
- [License](#license)

---

## What is KIN?

**KIN** is a voice-first platform for creating persistent AI characters that users can have natural, real-time voice conversations with.

KIN is **not** another generic AI chatbot with an avatar.

Characters created on KIN maintain persistent identities across days and weeks. They form evolving multi-dimensional relationships, retain selective personal memories across conversations, react emotionally with visual cues and voice cadence, switch naturally between languages, and communicate through ultra-low-latency bidirectional audio.

Over repeated conversations, a KIN doesn't simply retrieve text snippets from a vector database. **Their relationship with you evolves.**

---

## Why KIN? The Character is Not an AI Assistant

Most conversational AI products suffer from the same fundamental limitation: **omniscience without identity**.

| Generic AI Chatbots | KIN Characters |
|---|---|
| Answers every question identically | Grounded in defined role, backstory, quirks, and secrets |
| Instantly shifts persona upon user prompting | Preserves firm boundaries and conversational habits |
| Treats every user with the same neutral tone | Dynamically shifts demeanor based on interpersonal history |
| Dumps entire chat logs into context windows | Intelligently distills episodic memories (promises, conflicts, facts) |
| Voice is an afterthought TTS overlay | Ultra-low-latency bidirectional audio stream with natural interrupts |

> **The Persona Boundary Concept:**
> A French baker shouldn't suddenly become a senior software engineer just because the user asks a coding question. A sarcastic roommate shouldn't turn into a formal academic encyclopedia. KIN characters possess genuine emotional stakes, personal opinions, and conversational boundaries. The goal is not to make the AI answer everything—the goal is to make the character feel like someone who truly exists.

---

## The Core Product Experience

```text
┌───────────┐       ┌───────────┐       ┌───────────┐       ┌───────────┐       ┌───────────┐
│  IMAGINE  │  ──►  │  CREATE   │  ──►  │   MEET    │  ──►  │ REMEMBER  │  ──►  │  EVOLVE   │
└───────────┘       └───────────┘       └───────────┘       └───────────┘       └───────────┘
```

1. **Imagine**: Conceive a distinct character—their profession, backstory, vocal timbre, quirks, vulnerabilities, and secrets.
2. **Create**: Describe them naturally using your voice. Speak freely without navigating complex forms or configuration surveys.
3. **Meet**: Connect over a real-time, bidirectional voice call with natural turn-taking, human-like cadence, and expressive avatar presence.
4. **Remember**: After each call, KIN distills durable information—facts, preferences, shared jokes, promises, and conflicts—rather than storing bloated chat transcripts.
5. **Evolve**: Interpersonal dynamics develop over time across Trust, Familiarity, Affection, Respect, and Tension, unlocking new relationship milestones.

---

## Feature Highlights

<div align="center">
  <img src="assets/images/features.png" alt="KIN Feature Concepts" width="600" />
</div>

<br/>

### 🎙️ Voice-First Creation
Create rich characters simply by speaking. Gemini parses natural audio descriptions into complete persona schemas—including core identity, backstories, speech patterns, knowledge boundaries, and private secrets.

### 🧠 Persistent Episodic Memory
Characters remember what matters. Post-session cognitive extraction isolates key facts, user preferences, promises made, and shared experiences, preserving continuity across future conversations.

### ❤️ 5-Dimensional Relationship State
Relationships are persistent and dynamic. KIN tracks **Trust**, **Familiarity**, **Affection**, **Respect**, and **Tension** (0–100) alongside evolving connection levels from *New Acquaintance* to *Close Connection*.

### 🎭 Emotional Runtime & Dynamic Avatar
Characters experience real-time emotional shifts (`neutral`, `happy`, `amused`, `sad`, `defensive`, `excited`). Emotional momentum and decay directly influence the character's conversational tone and visual avatar reactions.

### 🌐 Natural Multilingual Switching
Characters switch languages naturally (such as English and Hindi / Hinglish) mid-conversation without breaking character, losing their accent, or violating persona boundaries.

### ⚡ Ultra-Low-Latency Real-Time Voice Calls
Powered by **Agora SD-RTN** and **Google Gemini Live**, calls deliver sub-second audio turn-taking with full client interruptibility and background minimization.

### 🗑️ Soft-Delete Archive & Character Bin
Every character follows a safe lifecycle: `Active` $\rightarrow$ `Soft-Deleted (Bin)` $\rightarrow$ `Restored` or `Permanently Purged`. Built-in safeguards prevent deletion during active calls.

---

## Product Showcase

<div align="center">
  <img src="docs/images/KIN_Banner_0.png" alt="KIN Handheld Showcase" width="100%" />
</div>

<br/>

### Core Interface Surfaces

<div align="center">
  <table>
    <tr>
      <td align="center" width="33%">
        <img src="docs/images/KIN_Home.png" alt="KIN Home Screen" width="260" /><br/>
        <b>Home & Character Library</b><br/>
        <sub>Browse active personas, initiate instant calls, and manage character archives.</sub>
      </td>
      <td align="center" width="33%">
        <img src="docs/images/KIN_Create.png" alt="Voice-First Creation" width="260" /><br/>
        <b>Voice-First Creation</b><br/>
        <sub>Describe any persona with your voice. Gemini structures traits and boundaries in seconds.</sub>
      </td>
      <td align="center" width="33%">
        <img src="docs/images/KIN_Studio.png" alt="Character Studio" width="260" /><br/>
        <b>Character Studio</b><br/>
        <sub>Inspect 5D relationship metrics, unlocked milestones, memories, and vocal settings.</sub>
      </td>
    </tr>
    <tr>
      <td align="center" width="33%">
        <img src="docs/images/live_call_KIN.png" alt="Live Call Screen" width="260" /><br/>
        <b>Live Real-Time Call</b><br/>
        <sub>Ultra-low-latency voice conversation with dynamic avatar reaction rings and emotion badges.</sub>
      </td>
      <td align="center" width="33%">
        <img src="docs/images/oncall_KIN.png" alt="On-Call Persistence" width="260" /><br/>
        <b>Global Minimized Call</b><br/>
        <sub>Keep conversations active in the background with persistent audio and one-tap return.</sub>
      </td>
      <td align="center" width="33%">
        <img src="docs/images/settings_KIN.png" alt="Settings & Permissions" width="260" /><br/>
        <b>Settings & Controls</b><br/>
        <sub>Microphone access verification, call chimes, Bin shortcut, and onboarding guide replay.</sub>
      </td>
    </tr>
  </table>
</div>

<br/>

<div align="center">
  <img src="docs/images/KIN_Banner_1.png" alt="KIN Philosophy and In-Hand Experience" width="100%" />
</div>

---

## Video Demonstrations

High-definition walkthrough recordings of KIN in action are available in the repository:

| Feature Walkthrough | Direct Recording Link | Description |
|---|---|---|
| 📞 **Real-Time Voice Call** | [docs/videos/call_KIN.mp4](docs/videos/call_KIN.mp4) | Low-latency voice interaction, avatar response rings, emotion shifts, and call controls. |
| 🎙️ **Voice Character Creation** | [docs/videos/create_KIN.mp4](docs/videos/create_KIN.mp4) | Speaking naturally to generate an expressive character profile and voice model. |
| 📊 **Character Studio & 5D State** | [docs/videos/studio_KIN.mp4](docs/videos/studio_KIN.mp4) | Exploring relationship stats, memories, persona guidelines, and knowledge boundaries. |
| 🏠 **Home & Call Switching** | [docs/videos/home_KIN.mp4](docs/videos/home_KIN.mp4) | Character library navigation, active call badges, and seamless switching guards. |
| ✨ **First-Launch Onboarding** | [docs/videos/onboarding_KIN.mp4](docs/videos/onboarding_KIN.mp4) | Guided onboarding explaining KIN's philosophy and voice-first interaction model. |
| 📖 **About KIN & Brand Story** | [docs/videos/about_KIN.mp4](docs/videos/about_KIN.mp4) | Interactive brand story detailing architectural pillars and character design tenets. |

---

## Demonstration Persona: Raj

KIN includes **Raj** as its default demonstration persona:

<div align="center">
  <table>
    <tr>
      <td width="160" align="center">
        <img src="assets/images/icon.png" width="120" alt="Raj Avatar" />
      </td>
      <td>
        <h3>Raj — The Sarcastic Roommate</h3>
        <ul>
          <li><b>Personality:</b> Sarcastic, overconfident, witty, secretly caring, fiercely defensive of his cooking.</li>
          <li><b>Conversational Habit:</b> Casually mixes Indian English and Hindi (<i>"Bhai, yaar, listen to me..."</i>).</li>
          <li><b>Knowledge Boundary:</b> Believes he is a Michelin-worthy chef; admits no fault when food burns; refuses to act like a generic assistant.</li>
          <li><b>Architecture Independence:</b> Raj is demonstration data only. The KIN architecture contains zero hardcoded Raj logic. Any user-created character possesses the identical capabilities, and Raj can be modified, soft-deleted, or permanently purged at will.</li>
        </ul>
      </td>
    </tr>
  </table>
</div>

---

## High-Level Architecture

KIN decouples client UI, conversational transport, cognitive orchestration, and persistent storage behind clean provider abstractions:

```mermaid
flowchart TB
    subgraph Client["Flutter Client (Dart 3.13 / Flutter 3.47)"]
        UI["UI Screens\n(Home · Studio · Creation · Call)"]
        CSM["CallSessionManager\n(Single-Call Invariant · Background Capsule)"]
        Sound["CallSoundService\n(Connecting / Connected / Ended Chimes)"]
        AgoraClient["Agora RTC Engine SDK\n(Raw Audio Stream)"]
    end

    subgraph Backend["FastAPI Backend Service (Python 3.13)"]
        API["REST Endpoints\n(/characters · /runtime · /speech)"]
        Creator["CreatorAgent\n(Voice-to-Persona Extractor)"]
        RuntimeAgent["RuntimeAgent\n(Context Assembly & Boundaries)"]
        MemoryEngine["MemoryEngine\n(Episodic Fact & Event Distillation)"]
        EmotionEngine["EmotionEngine\n(Momentum & Decay Tracker)"]
        RelEngine["RelationshipEngine\n(5D Evolution & Milestones)"]
        DB[(SQLite kin.db\nAuto-migrating)]
    end

    subgraph Cloud["Real-Time AI Infrastructure"]
        AgoraCloud["Agora SD-RTN & Cloud Agents\n(Bidirectional Audio Channel)"]
        GeminiLive["Google Gemini 2.0 Flash / Live\n(Multimodal LLM & Native Voice)"]
    end

    UI --> CSM
    CSM --> Sound
    CSM --> AgoraClient
    AgoraClient <===>|"Ultra-Low Latency Audio"| AgoraCloud
    CSM -->|"Session Lifecycle (REST)"| API

    API --> Creator
    API --> RuntimeAgent
    API --> MemoryEngine
    API --> EmotionEngine
    API --> RelEngine

    Creator --> GeminiLive
    RuntimeAgent --> GeminiLive
    MemoryEngine --> GeminiLive

    AgoraCloud <===>|"Bidirectional Audio"| GeminiLive

    Creator --> DB
    RuntimeAgent --> DB
    MemoryEngine --> DB
    RelEngine --> DB
```

For complete sequence diagrams, memory distillation schemas, and state machine lifecycles, see [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

---

## Conversational Runtime Flow

Every conversation on KIN follows an authoritative, lifecycle-managed pipeline:

```text
1. Call Initiated       ──► Client requests token & runtime session from backend
2. Channel Established  ──► Agora SD-RTN joins client and launches Gemini Cloud Agent
3. Context Assembled    ──► Persona backstory + knowledge limits + 5D metrics + top memories injected
4. Real-Time Exchange   ──► Bidirectional audio streaming with natural turn-taking & interrupts
5. Live State Tracking  ──► Client tracks conversational state (listening, thinking, speaking)
6. Call Concluded       ──► Client leaves channel; CallSessionManager triggers post-session pipeline
7. Memory Distillation  ──► Backend extracts durable episodic memories (facts, promises, conflicts)
8. 5D Evolution         ──► Trust, Familiarity, Affection, Respect, and Tension recalibrated
9. State Persisted      ──► Memories and updated relationship state written to SQLite database
10. Future Retrieval    ──► Next call retrieves fresh memories and evolved relationship depth
```

---

## Memory & Relationship Dynamics

### The 5-Dimensional Relationship Model
Rather than flattening user affinity into a single scalar score, KIN evaluates relationships across five distinct human vectors (0–100):

| Vector | Meaning | Low Value (0–30) | High Value (70–100) |
|---|---|---|---|
| **Trust** | Reliability and openness | Guarded, suspicious | Confides secrets, highly candid |
| **Familiarity** | Shared context and time | Formal, feels like a stranger | Casual shorthand, refers to past events |
| **Affection** | Warmth and emotional bond | Cool, distant | Deeply warm, protective |
| **Respect** | Regard for judgment & skill | Dismissive, skeptical | Values advice, holds in high esteem |
| **Tension** | Conflict and friction | Relaxed, smooth | Defensive, snappy, guarded |

### Connection Levels
Cumulative scores determine the character's overall connection tier:
* `New Acquaintance` (Initial meeting)
* `Getting Familiar` (Shared topics established)
* `Comfortable` (Casual rapport and banter)
* `Close Connection` (Deep trust and shared secrets)
* `Tense / Strained` (Elevated friction requiring resolution)

---

## Technology Stack

| Layer | Component | Version / Library | Responsibility |
|---|---|---|---|
| **Frontend** | Framework | Flutter 3.47.5 / Dart 3.13.4 | Cross-platform mobile & desktop UI |
| | Design System | Custom KinBrand Dark System | Deep midnight (`#08080A`), seashell typography, coral-violet gradients |
| | Voice Transport | `agora_rtc_engine: ^6.6.4` | Low-latency audio transmission via Agora SD-RTN |
| | Audio Feedback | `audioplayers: ^6.0.0` | Call connecting, connected, and ended sound chimes |
| | Audio Capture | `record: ^5.1.2` | High-fidelity voice input for character creation |
| | Navigation | Overlay + Custom Router | Single active call invariant & minimized floating banner |
| **Backend** | Framework | Python 3.13.15 + FastAPI 0.115 | Asynchronous REST API service |
| | Database | SQLite 3 (`backend/data/kin.db`) | Persistence with auto-migrations and foreign key cascades |
| | Token Service | `agora-token-builder` | Ephemeral RTC token issuance with expiration bounds |
| | Cognitive Layer | `google-genai` (Gemini 2.0 Flash) | Voice transcription, persona structuring, memory extraction |
| | Real-Time Agent | Agora Cloud Voice Agent SDK | Low-latency voice-to-voice bidirectional pipeline |
| **Testing** | Client Tests | `flutter_test` (62 tests) | Responsive multi-viewport, sound lifecycle, Bin, and studio tests |
| | Server Tests | `pytest` + `pytest-asyncio` (70 tests) | 100% pass across API, relationship math, and memory extraction |

---

## Repository Structure

```text
kin_product/
├── README.md                      # Primary visual product documentation & overview
├── LICENSE                        # MIT License (© 2026 Shubham Singh Ranswal)
├── SECURITY.md                    # Security policy & credential isolation guidelines
├── CONTRIBUTING.md                # Development standards & pull request guidelines
├── .env.example                   # Master environment configuration template
├── pubspec.yaml                   # Flutter package dependencies & asset declarations
│
├── docs/                          # Authoritative technical documentation
│   ├── ARCHITECTURE.md            # Detailed system architecture & Mermaid diagrams
│   ├── DEVELOPMENT.md             # Developer onboarding, commands, and workflows
│   ├── DATABASE.md                # SQLite schema, index layouts, and cascading rules
│   ├── images/                    # UI screenshots, cover banners, and device mockups
│   └── videos/                    # HD video recordings of product workflows
│
├── lib/                           # Flutter application source code
│   ├── main.dart                  # Application entrypoint & onboarding gate
│   ├── app.dart                   # KinApp root, theme configuration, and home page
│   ├── core/
│   │   ├── config/                # Dynamic backend resolution (localhost vs 10.0.2.2)
│   │   ├── services/              # Permissions, local preferences, and call chimes
│   │   └── theme/                 # KinBrand tokens, typography, and vector assets
│   ├── features/
│   │   ├── about/                 # Brand story, philosophy, and architectural pillars
│   │   ├── call/                  # KinCallPage, CallSessionManager, minimized capsule
│   │   ├── character/             # Character API client and BinPage archive
│   │   ├── character_creation/    # Voice-first character creation & preview studio
│   │   ├── onboarding/            # 3-Step first-launch onboarding walkthrough
│   │   └── settings/              # Audio controls, mic check, and onboarding replay
│   └── models/                    # Pydantic-aligned Dart data models
│
├── backend/                       # FastAPI backend application
│   ├── requirements.txt           # Python backend dependencies
│   ├── .env.example               # Backend credential template
│   ├── data/
│   │   └── kin.db                 # SQLite database (characters, memories, relationships)
│   ├── app/
│   │   ├── main.py                # FastAPI routes and endpoint handlers
│   │   ├── dependencies.py        # Repository dependency injection
│   │   ├── agents/                # CreatorAgent, RuntimeAgent, prompt builders
│   │   ├── models/                # Pydantic schemas (Character, Memory, Relationship)
│   │   ├── repositories/          # SQLite repositories with auto-migrations
│   │   └── services/              # Agora RTC, token issuance, and EmotionEngine
│   └── tests/                     # Comprehensive Pytest test suite (70 tests)
│
├── assets/                        # Static application assets
│   ├── images/                    # Vector symbols, official wordmarks, and feature bars
│   └── sounds/                    # Audio chimes (connecting, connected, ended)
│
└── test/                          # Flutter unit, widget, and responsive test suite (62 tests)
```

---

## Getting Started

### Prerequisites

* **Flutter SDK**: `^3.47.5` (Dart `^3.13.4`)
* **Python**: `3.13+`
* **Google Gemini API Key**: [Google AI Studio](https://aistudio.google.com/)
* **Agora Developer Account**: App ID and App Certificate from [Agora Console](https://console.agora.io/)

---

### 1. Backend Setup

```bash
# Navigate to backend directory
cd backend

# Create and activate virtual environment
python -m venv .venv

# Windows (PowerShell):
.venv\Scripts\Activate.ps1
# macOS / Linux:
source .venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Create environment file from template
cp .env.example .env
```

Open `.env` and fill in your credentials:
```dotenv
GEMINI_API_KEY=your_gemini_api_key_here
AGORA_APP_ID=your_agora_app_id_here
AGORA_APP_CERTIFICATE=your_agora_app_certificate_here
AGORA_CUSTOMER_ID=your_agora_customer_id_here
AGORA_CUSTOMER_SECRET=your_agora_customer_secret_here
```

Start the backend server:
```bash
uvicorn app.main:app --reload --port 8000
```
Interactive Swagger documentation is immediately available at [http://localhost:8000/docs](http://localhost:8000/docs).

---

### 2. Flutter Client Setup

From the repository root:

```bash
# Install dependencies
flutter pub get

# Launch on Android Emulator (auto-routes to http://10.0.2.2:8000):
flutter run -d android

# Launch on Chrome / Web (routes to http://localhost:8000):
flutter run -d chrome

# Launch on Windows Desktop:
flutter run -d windows
```

To connect to a custom backend URL:
```bash
flutter run --dart-define=KIN_BACKEND_URL=https://api.yourdomain.com
```

---

## Environment Configuration

All environment variables are documented in [.env.example](.env.example):

| Variable | Location | Required | Purpose |
|---|---|---|---|
| `GEMINI_API_KEY` | Backend | **Yes** | Voice transcription, character extraction, memory distillation |
| `AGORA_APP_ID` | Backend | **Yes** | Agora RTC communication and channel token generation |
| `AGORA_APP_CERTIFICATE` | Backend | **Yes** | Secure RTC token signing |
| `AGORA_CUSTOMER_ID` | Backend | Optional | Agora Cloud Agent REST API authorization |
| `AGORA_CUSTOMER_SECRET` | Backend | Optional | Agora Cloud Agent REST API authorization |
| `KIN_BACKEND_URL` | Flutter Client | Optional | Remote backend base URL (defaults to auto-detected local environment) |

> **Security Mandate**: Client applications never receive Agora App Certificates or Gemini API keys. All tokens and sessions are issued ephemerally by the backend. See [SECURITY.md](SECURITY.md) for details.

---

## Verification & Testing

KIN enforces 100% test passing rates across both client and backend suites:

```bash
# 1. Run Flutter static analysis (0 warnings / 0 errors)
flutter analyze

# 2. Run Flutter test suite (62 tests passing)
flutter test

# 3. Run Backend pytest suite (70 tests passing)
backend\.venv\Scripts\pytest backend\tests -v
```

**Total Verified Tests**: **132 / 132 Passing**

---

## Documentation Links

For comprehensive technical deep dives, consult the dedicated documentation files:

* 📐 **[System Architecture](docs/ARCHITECTURE.md)**: Deep dive into the runtime engine, Agora RTC integration, post-session extraction, and Mermaid state machines.
* 🛠️ **[Developer Guide](docs/DEVELOPMENT.md)**: Setup prerequisites, local emulator routing, database reset procedures, and debugging tips.
* 🗄️ **[Database Reference](docs/DATABASE.md)**: SQLite schema layouts, column types, auto-migrations, indexing, and foreign key cascades.
* 🔒 **[Security Policy](SECURITY.md)**: Zero-client-secret philosophy, ephemeral token isolation, and vulnerability disclosure.
* 🤝 **[Contributing Guidelines](CONTRIBUTING.md)**: Coding standards, architecture rules, and pull request procedures.

---

## Built For

**AI Mobile Coders / Agora Voice AI Hackathon 2026**

Demonstrating the convergence of ultra-low-latency real-time voice infrastructure (Agora SD-RTN) and multimodal intelligence (Google Gemini) to create persistent, evolving AI characters that feel genuinely alive.

---

## Roadmap

* [ ] **Expressive Video Avatar**: 3D mesh rendering and real-time lip-sync synchronized to audio stream.
* [ ] **Multi-Character Conversations**: Group calls with multiple KIN characters interacting simultaneously.
* [ ] **Spatial Audio**: Directional audio positioning based on avatar location in virtual spaces.
* [ ] **Custom Voice Cloning**: Training personalized vocal timbres directly from client audio samples.

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

Copyright © 2026 **Shubham Singh Ranswal**. All rights reserved.

<img src="https://komarev.com/ghpvc/?username=shubhamranswal&color=00000000&label=" width="1" height="1" />
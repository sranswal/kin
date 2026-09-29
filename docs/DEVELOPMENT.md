# KIN Developer Guide

This guide walks through configuring, developing, and testing both the Flutter client and the FastAPI backend service.

---

## 1. Prerequisites

Verify your local environment has the required toolchains installed:

| Tool | Version Requirement | Verified In Repo |
|---|---|---|
| **Flutter SDK** | `^3.47.0` | `3.47.5` |
| **Dart SDK** | `^3.13.0` | `3.13.4` |
| **Python** | `>= 3.10` | `3.13.15` |
| **Git** | `2.x` | `2.x` |

---

## 2. Backend Setup & Execution

### 2.1 Create Virtual Environment & Install Dependencies
From the repository root:

```bash
# Navigate to backend directory
cd backend

# Create Python virtual environment
python -m venv .venv

# Activate virtual environment
# Windows (PowerShell):
.venv\Scripts\Activate.ps1
# Windows (cmd):
.venv\Scripts\activate.bat
# macOS / Linux:
source .venv/bin/activate

# Install requirements
pip install -r requirements.txt
```

### 2.2 Configure Environment Variables
Copy `.env.example` to `.env` inside `backend/`:

```bash
cp .env.example .env
```

Edit `backend/.env` with your provider credentials:

```dotenv
# Required for Gemini LLM, voice transcription, memory extraction & emotion engine
GEMINI_API_KEY=your_gemini_api_key_here

# Required for Agora RTC & Cloud Agents
AGORA_APP_ID=your_agora_app_id_here
AGORA_APP_CERTIFICATE=your_agora_app_certificate_here
AGORA_CUSTOMER_ID=your_agora_customer_id_here
AGORA_CUSTOMER_SECRET=your_agora_customer_secret_here

# Optional: Speech provider override (default: "gemini")
KIN_SPEECH_PROVIDER=gemini
```

### 2.3 Run the Backend Server
```bash
uvicorn app.main:app --reload --port 8000
```

The service will start on `http://localhost:8000`.

### 2.4 Interactive OpenAPI Documentation
Once running, explore and test the endpoints directly:
- **Swagger UI**: [http://localhost:8000/docs](http://localhost:8000/docs)
- **ReDoc**: [http://localhost:8000/redoc](http://localhost:8000/redoc)

---

## 3. Flutter Application Setup & Execution

### 3.1 Install Flutter Dependencies
From the repository root:

```bash
flutter pub get
```

### 3.2 Run the Application

#### Web / Windows / macOS / Linux Desktop
```bash
flutter run -d chrome
# OR
flutter run -d windows
```
*By default, non-Android targets automatically connect to `http://localhost:8000`.*

#### Android Emulator
```bash
flutter run -d android
```
*The Flutter app automatically uses `http://10.0.2.2:8000` when running on an Android emulator to route to the host machine's backend.*

#### Custom Backend URL Override
To point to a remote server or specific IP address:
```bash
flutter run --dart-define=KIN_BACKEND_URL=https://your-kin-backend.com
```

---

## 4. Running Verification & Test Suites

Always run the full test suite before committing changes:

### 4.1 Flutter Static Analysis
```bash
flutter analyze
```
*Expected: `No issues found!`*

### 4.2 Flutter Test Suite (62 Tests)
```bash
flutter test
```
*Covers widget smoke tests, character creation, Character Studio relationship cards, dynamic avatar reactions, minimized call banner responsiveness, bin soft-delete protection, and multi-viewport tests.*

### 4.3 Backend Pytest Suite (70 Tests)
```bash
# From repository root (Windows):
backend\.venv\Scripts\pytest backend\tests -v

# From backend directory (macOS/Linux):
pytest tests -v
```
*Covers Agora token generation, character CRUD, soft-delete & bin cascading, creator agent, emotion engine momentum, memory extraction, session lifecycle, speech providers, and voice selection.*

---

## 5. Resetting Local Development State

To reset the database and return to a clean seeded demonstration state:

```bash
# Stop backend server, then delete the local SQLite database:
rm backend/data/kin.db

# Restart the backend:
uvicorn app.main:app --reload --port 8000
```
*On launch, the backend will recreate `backend/data/kin.db` and re-seed the demonstration character (Raj).*

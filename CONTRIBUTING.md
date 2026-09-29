# Contributing to KIN

Thank you for your interest in contributing to KIN! We welcome contributions that maintain product focus, code quality, and architectural consistency.

---

## Development Setup

1. **Prerequisites**:
   - Flutter SDK `^3.47` (Dart `^3.13`)
   - Python `3.10`+ (Python `3.13` recommended)
   - Git

2. **Backend Setup**:
   ```bash
   cd backend
   python -m venv .venv
   # Windows:
   .venv\Scripts\activate
   # macOS/Linux:
   source .venv/bin/activate
   pip install -r requirements.txt
   cp .env.example .env
   # Add your GEMINI_API_KEY and AGORA_* credentials to .env
   ```

3. **Flutter Client Setup**:
   ```bash
   flutter pub get
   ```

---

## Coding Standards

- **Dart / Flutter**:
  - Adhere to `analysis_options.yaml` (`flutter_lints`).
  - Keep domain logic decoupled from UI surfaces.
  - Avoid unnecessary third-party package dependencies.
  - Never embed secrets or API keys in the Flutter application.

- **Python / FastAPI**:
  - Follow PEP 8 guidelines and type annotations.
  - Route handlers should remain lean and delegate business logic to agents/repositories/services.
  - Use Pydantic models for request/response serialization and validation.

---

## Testing & Verification

Every pull request must pass the full test and analysis suites:

```bash
# 1. Analyze Flutter code (must report 0 issues)
flutter analyze

# 2. Run Flutter test suite
flutter test

# 3. Run Backend pytest suite
cd backend
pytest tests -v
```

---

## Pull Request Guidelines

1. Create a descriptive feature branch from `main`.
2. Keep PRs focused on a single responsibility or bug fix.
3. Add regression tests for any new or modified behavior.
4. Ensure documentation in `docs/` is updated if architectural or schema changes occur.

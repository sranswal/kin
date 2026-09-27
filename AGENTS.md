# KIN Engineering Instructions

## Product

KIN is a platform for creating persistent AI characters that users can have real-time conversations with.

KIN is not a generic AI chatbot.

The core product experience is:

Imagine → Create → Meet → Remember → Evolve.

A user creates a character by describing their personality, backstory, appearance, voice, language, emotions, memories and behavior.

They then have a real-time video-call-style conversation with that character.

The character should:

- maintain a persistent identity
- remain in character
- remember important things about the user
- develop a relationship with the user
- react emotionally
- have a distinct voice
- support multiple languages
- switch languages naturally
- visually react during conversation

## Current primary demonstration character

Raj is the first demonstration character.

Raj is a sarcastic, overconfident Indian roommate who:

- believes he is an excellent cook
- steals the user's food
- rarely admits when he is wrong
- speaks English and Hindi
- has a casual Indian speaking style
- reacts emotionally during conversation

Raj is demonstration data only.

The application architecture MUST NOT contain Raj-specific business logic.

The character system must support arbitrary characters.

---

# Architecture Principles

## Character Definition

A character contains:

- identity
- appearance
- personality
- backstory
- motivations
- goals
- behavioral rules
- secrets
- languages
- voice identity

## Character Runtime State

Runtime state is separate from the character definition.

Runtime state contains:

- current emotion
- current mood
- current goals
- current conversation state
- relationship state
- relevant memories

## Memory

Memory is persistent information the character considers important.

Memory types may include:

- facts
- preferences
- events
- promises
- conflicts
- shared experiences
- secrets
- relationship events

Do not blindly store every conversation message as long-term memory.

## Relationship

The relationship between a character and a user is persistent.

Potential dimensions:

- trust
- affection
- respect
- familiarity
- suspicion
- tension

These values should influence future behavior.

## Emotion

Emotion is runtime state.

Possible states include:

- neutral
- happy
- amused
- sad
- angry
- confused
- surprised
- embarrassed
- defensive
- excited

Emotion should affect:

- response behavior
- voice style
- avatar expression

---

# AI Architecture

Do not couple KIN to one AI vendor.

Use provider abstractions.

Primary initial providers:

- Google Gemini
- Agora

Agora is responsible for real-time communication/conversational infrastructure.

Gemini is the initial intelligence/voice provider.

Voice providers must be abstracted so that specialized providers can be added later.

Potential future providers include open-source Indian-language voice models.

Do not make an open-source Hindi TTS model a hard dependency until latency, quality and streaming performance have been evaluated.

---

# Core Systems

The backend should eventually contain these conceptual systems:

- Character Engine
- Character Creator Agent
- Character Runtime
- Memory Engine
- Relationship Engine
- Emotion Engine
- Voice Provider
- LLM Provider
- Realtime/Agora Provider
- Avatar Provider

Do not prematurely implement all of them.

Build incrementally.

---

# Product UX

The primary screens are:

1. Home
2. Create KIN
3. Character Studio
4. Call

Character creation should be voice-first.

Users should not need to fill out a long form to create a character.

Users should be able to modify characters naturally:

"Make him more sarcastic."

"Give her a deeper voice."

"Make him speak Hindi."

---

# Important Engineering Rules

1. Inspect the existing code before modifying it.

2. Do not rewrite working code unnecessarily.

3. Do not delete existing functionality without explaining why.

4. Reuse existing dependencies and architecture where reasonable.

5. Keep domain logic separate from UI.

6. Keep provider integrations behind interfaces/adapters.

7. Never expose API keys in the Flutter application.

8. Never commit secrets.

9. Use environment variables for credentials.

10. Do not invent third-party APIs or SDK parameters. Verify them against current official documentation.

11. Keep the application runnable after every milestone.

12. Do not implement future functionality unless explicitly requested.

13. Prefer simple implementations over premature abstraction.

14. Do not create Raj-specific code.

15. Write tests for important backend/domain logic.

16. Run relevant tests/builds after changes.

17. When a task is ambiguous, inspect the repository first and explain the ambiguity before making large architectural changes.

---

# Development Strategy

Implement in milestones.

Do not attempt to build the entire product in one pass.

Preferred order:

1. Existing repository audit
2. Architecture alignment
3. Character data model
4. Character CRUD
5. Voice-first character creation
6. Agora + Gemini real-time voice spike
7. Character runtime
8. Memory
9. Relationship state
10. Emotion
11. Multilingual interaction
12. Avatar reactions
13. Product polish

At each milestone:

- inspect current code
- implement only the milestone
- run tests/build
- summarize changes
- identify remaining risks

Never silently move to the next milestone.

---

# Product Quality Bar

The goal is not to make an AI chatbot with an avatar.

The goal is to make the user feel:

"I am talking to a character."

If a feature makes the character feel more alive, prioritize it.

If a feature merely adds another AI checkbox, deprioritize it.
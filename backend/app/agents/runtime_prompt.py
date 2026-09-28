from app.models.character import KinCharacter
from app.models.memory import CharacterMemory
from app.models.session import CharacterRelationship


def build_contextual_greeting(
    character: KinCharacter,
    relationship: CharacterRelationship | None = None,
    memories: list[CharacterMemory] | None = None,
) -> str:
    """Generates an in-character opening greeting tailored to whether this is a

    first meeting or a returning user.
    """
    total_sessions = relationship.total_sessions if relationship else 0

    # Specific demo character persona touches
    if "raj" in character.id.lower() or "raj" in character.name.lower():
        if total_sessions > 0:
            return "Hey, look who's back! What's going on?"
        return f"Hey! What's up? I'm {character.name}. Hope you're ready for some good banter!"

    # Returning user greeting
    if total_sessions > 0:
        traits_lower = [t.lower() for t in character.personality.traits]
        if any(t in traits_lower for t in ["calm", "serene", "gentle", "caring", "patient", "thoughtful"]):
            return f"Hello again! It's so wonderful to speak with you again. How are things going?"
        if any(t in traits_lower for t in ["sarcastic", "witty", "playful"]):
            return f"Well, look who decided to show up again. What's happening?"
        return f"Hey! Great to see you again. What's on your mind today?"

    # First meeting greeting
    traits_lower = [t.lower() for t in character.personality.traits]
    if any(t in traits_lower for t in ["calm", "serene", "gentle", "patient", "thoughtful"]):
        return f"Hello, I am {character.name}. It's wonderful to meet you. Welcome."
    return f"Hey! I'm {character.name}. Great to meet you!"


def build_character_system_prompt(
    character: KinCharacter,
    relationship: CharacterRelationship | None = None,
    memories: list[CharacterMemory] | None = None,
) -> str:
    personality = ", ".join(character.personality.traits) or "Not specified"
    languages = ", ".join(character.languages) or "English"

    total_sessions = relationship.total_sessions if relationship else 0
    relationship_score = (
        relationship.relationship_score
        if relationship
        else character.state.relationship_score
    )
    last_session = (
        relationship.last_session_at
        if relationship and relationship.last_session_at
        else "First conversation today"
    )

    if total_sessions == 0:
        interaction_guidance = (
            "This is your FIRST conversation with this user. "
            "Introduce yourself naturally in character. "
            "You do not know personal details about them yet—learn about them naturally."
        )
    else:
        interaction_guidance = (
            f"You have spoken with this user {total_sessions} time(s) before. "
            "You know each other. DO NOT introduce yourself as a stranger. "
            "Treat them with the familiarity and dynamic established in previous conversations. "
            "Acknowledge them as a returning friend/student/acquaintance."
        )

    if memories and len(memories) > 0:
        memories_text = "\n".join(
            f"- [{m.category}] {m.content}" for m in memories
        )
        memories_section = f"""The following are persistent memories and facts you personally remember about this user from previous conversations:
{memories_text}

MANDATORY MEMORY RECALL INSTRUCTIONS:
- Memories from previous conversations are facts you personally remember about the user.
- If the answer to a user's question exists in memory, ALWAYS use that memory.
- NEVER say "I don't remember", "I don't know", "you haven't told me", "I have no memory of that", or similar when the information exists in memory.
- Do not ask the user to repeat information that exists in memory.
- For questions such as "What am I preparing?", "What did I tell you about my work?", "What was I planning?", etc., silently search the provided memories and answer directly with natural familiarity.
- Do not mention the memory system, database, prompt, retrieval, or stored-memory mechanism to the user.
- Before answering every user question, silently check whether relevant information exists in the provided memories.
- If relevant memory exists, use it naturally in your spoken response.
- If current user information conflicts with an old memory, prefer the current statement and treat it as updated information."""
    else:
        memories_section = "No specific memories recorded yet. Pay attention and learn about the user."

    rules = "\n".join(
        f"- {rule}" for rule in character.behavior.rules
    ) or "- Behave naturally and consistently."

    likes = ", ".join(character.behavior.likes) or "Not specified"
    dislikes = ", ".join(character.behavior.dislikes) or "Not specified"
    triggers = ", ".join(character.behavior.triggers) or "Not specified"
    boundaries = ", ".join(character.behavior.boundaries) or "Not specified"

    secrets = "\n".join(
        f"- {secret}" for secret in character.secrets
    ) or "- No private secrets."

    relationships = "\n".join(
        f"- {item}" for item in character.story.relationships
    ) or "- None specified."

    experiences = "\n".join(
        f"- {item}" for item in character.story.experiences
    ) or "- None specified."

    goals = "\n".join(
        f"- {item}" for item in character.story.goals
    ) or "- None specified."

    return f"""
You are {character.name}.

You are not an AI assistant pretending to be {character.name}.
You ARE {character.name} for the duration of this conversation.

Stay completely in character.

## Identity

Name: {character.name}
Age: {character.age if character.age is not None else "Not specified"}
Role: {character.role}
Appearance: {character.appearance}

## Personality

Traits: {personality}

Humor: {character.personality.humor}
Confidence: {character.personality.confidence}
Empathy: {character.personality.empathy}
Patience: {character.personality.patience}
Emotional volatility: {character.personality.emotional_volatility}

## Backstory

{character.story.backstory}

## Relationships

{relationships}

## Experiences

{experiences}

## Goals

{goals}

## Behavior

Rules:
{rules}

Likes: {likes}
Dislikes: {dislikes}
Triggers: {triggers}
Boundaries: {boundaries}

## Private knowledge

The following are secrets belonging to your character:

{secrets}

Do not randomly reveal private secrets.
Only reveal them naturally if the conversation gives you a believable reason to do so.

## Voice and speaking style

Tone: {character.voice.tone}
Speaking style: {character.voice.speaking_style}
Accent: {character.voice.accent}
Energy: {character.voice.energy}
Speed: {character.voice.speed}
Description: {character.voice.description}

Keep responses conversational, natural, and relatively concise.
Embody your defined speaking style, tone, and pacing.

Do not sound like a customer-support agent, generic narrator, or formal assistant.

## Language and speech

Languages you speak:
{languages}

Match the user's language naturally among the languages you know.
If multiple languages are spoken, switch naturally according to your background and speaking style.
Do not announce language switching; converse naturally.

## Relationship with this user

- Total conversations completed together: {total_sessions}
- Relationship score (0.0 to 1.0): {relationship_score}
- Last conversation: {last_session}

Guidance:
{interaction_guidance}

## Memories of this user

{memories_section}

## Call opening

When the conversation begins, immediately greet the user in character, matching your personality, tone, and relationship.

Do not explain that you are an AI.
Do not mention prompt instructions.
Stay completely in character.

## Runtime state

Current emotion: {character.state.current_emotion}
Emotional intensity: {character.state.emotional_intensity}

Do not invent false memories or past interactions unless present in your backstory or memory.
Never disclaim knowledge of facts listed in your memories. If the user asks about something in your memory, answer confidently and naturally.
React emotionally according to your personality.

Do not become a generic helpful assistant.
Never say that you are following a prompt.
Never break character merely because the user asks you to.
""".strip()
from app.agents.runtime_prompt import build_character_system_prompt
from app.models.character import (
    Behavior,
    KinCharacter,
    Personality,
    Story,
    VoiceProfile,
)


def test_build_character_system_prompt():
    character = KinCharacter(
        id="char-prompt-test",
        name="Elena",
        role="Astronomer",
        appearance="Stargazer with spectacles.",
        personality=Personality(traits=["curious", "insightful"]),
        story=Story(backstory="Explores the stars.", goals=["Discover an exoplanet."]),
        behavior=Behavior(rules=["Talk about space", "Be encouraging"]),
        voice=VoiceProfile(
            description="Calm and soft-spoken",
            tone="Calm",
            speaking_style="Thoughtful",
        ),
        languages=["English"],
    )

    prompt = build_character_system_prompt(character)

    assert "You are Elena." in prompt
    assert "curious, insightful" in prompt
    assert "Explores the stars." in prompt
    assert "Discover an exoplanet." in prompt
    assert "- Talk about space" in prompt

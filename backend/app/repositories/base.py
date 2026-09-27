from abc import ABC, abstractmethod
from app.models.character import KinCharacter


class CharacterRepository(ABC):
    """Abstract interface for character persistence."""

    @abstractmethod
    def get(self, character_id: str) -> KinCharacter | None:
        """Retrieve a character by ID."""
        pass

    @abstractmethod
    def list(self) -> list[KinCharacter]:
        """List all saved characters."""
        pass

    @abstractmethod
    def create(self, character: KinCharacter) -> KinCharacter:
        """Persist a new character."""
        pass

    @abstractmethod
    def update(self, character: KinCharacter) -> KinCharacter:
        """Update an existing character."""
        pass

    @abstractmethod
    def delete(self, character_id: str) -> bool:
        """Delete a character by ID."""
        pass

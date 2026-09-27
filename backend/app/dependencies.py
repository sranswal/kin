from functools import lru_cache
from app.repositories.base import CharacterRepository
from app.repositories.sqlite import SQLiteCharacterRepository


@lru_cache(maxsize=1)
def get_character_repository() -> CharacterRepository:
    """Dependency provider returning singleton SQLiteCharacterRepository."""
    return SQLiteCharacterRepository()

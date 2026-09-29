# KIN Database Documentation

## 1. Storage Overview

KIN uses **SQLite** for zero-configuration, robust local persistence. The database is located by default at:

```text
backend/data/kin.db
```

The database and required schema are automatically created on backend startup if the file does not exist.

---

## 2. Entity-Relationship Diagram

```mermaid
erDiagram
    characters ||--o{ character_memories : "has many"
    characters ||--o{ conversation_sessions : "participates in"
    characters ||--o{ character_relationships : "develops"

    characters {
        TEXT id PK
        TEXT name
        TEXT role
        TEXT data "Full JSON KinCharacter model"
        TIMESTAMP deleted_at "NULL when active, ISO8601 when in Bin"
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }

    app_metadata {
        TEXT key PK
        TEXT value
    }

    character_memories {
        TEXT id PK
        TEXT character_id FK
        TEXT user_id
        TEXT session_id FK
        TEXT content
        TEXT category "fact, preference, event, promise, conflict..."
        REAL importance "0.0 to 1.0"
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }

    conversation_sessions {
        TEXT id PK
        TEXT character_id FK
        TEXT user_id
        TEXT channel "Agora channel name"
        TEXT agent_id "Agora Cloud Agent ID"
        TEXT status "active, ended, failed"
        TIMESTAMP started_at
        TIMESTAMP ended_at
    }

    character_relationships {
        TEXT character_id PK, FK
        TEXT user_id PK
        REAL relationship_score "0.0 to 1.0"
        INTEGER trust "0 to 100"
        INTEGER familiarity "0 to 100"
        INTEGER affection "0 to 100"
        INTEGER respect "0 to 100"
        INTEGER tension "0 to 100"
        TEXT milestones "JSON array of milestone strings"
        INTEGER total_sessions
        TIMESTAMP last_session_at
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }
```

---

## 3. Schema Definitions

### 3.1 `characters`
Stores core character definitions, voice configuration, knowledge boundaries, and current emotional state.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `TEXT` | `PRIMARY KEY` | Unique slug or UUID identifier (e.g. `raj-roommate-001`). |
| `name` | `TEXT` | `NOT NULL` | Character display name. |
| `role` | `TEXT` | `NOT NULL` | Character profession or role (sets knowledge boundaries). |
| `data` | `TEXT` | `NOT NULL` | Serialized Pydantic JSON string containing full character definition. |
| `deleted_at` | `TIMESTAMP` | `DEFAULT NULL` | `NULL` for active characters; ISO 8601 UTC timestamp when soft-deleted to Bin. |
| `created_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Creation timestamp. |
| `updated_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Last updated timestamp. |

---

### 3.2 `app_metadata`
Stores application-level flags and migration markers.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `key` | `TEXT` | `PRIMARY KEY` | Metadata key identifier. |
| `value` | `TEXT` | `NOT NULL` | Metadata value (e.g. `key='demo_seeded', value='true'`). |

---

### 3.3 `character_memories`
Stores durable facts, preferences, promises, and events learned during conversations.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `TEXT` | `PRIMARY KEY` | UUID of memory entry. |
| `character_id` | `TEXT` | `NOT NULL` | References `characters.id`. |
| `user_id` | `TEXT` | `NOT NULL` | User identifier (default: `default_user`). |
| `session_id` | `TEXT` | `NULLABLE` | Optional reference to originating `conversation_sessions.id`. |
| `content` | `TEXT` | `NOT NULL` | Synthesized statement of memory. |
| `category` | `TEXT` | `NOT NULL` | One of: `fact`, `preference`, `event`, `promise`, `conflict`, `shared_experience`, `relationship`. |
| `importance` | `REAL` | `NOT NULL` | Normalized importance score from `0.0` to `1.0`. |
| `created_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Timestamp created. |
| `updated_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Timestamp updated. |

**Indexes**:
- `idx_memories_char_user`: Composite index on `(character_id, user_id, importance DESC)` for rapid top-K memory retrieval during call initialization.

---

### 3.4 `conversation_sessions`
Tracks active and concluded real-time voice sessions.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `TEXT` | `PRIMARY KEY` | Unique session ID. |
| `character_id` | `TEXT` | `NOT NULL` | References `characters.id`. |
| `user_id` | `TEXT` | `NOT NULL` | User identifier. |
| `channel` | `TEXT` | `NOT NULL` | Agora RTC channel name (e.g. `kin-raj-roommate-a1b2c3d4e5`). |
| `agent_id` | `TEXT` | `NULLABLE` | Remote Agora Cloud Agent ID. |
| `status` | `TEXT` | `NOT NULL` | One of: `active`, `ended`, `failed`. |
| `started_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Session start timestamp. |
| `ended_at` | `TIMESTAMP` | `NULLABLE` | Session termination timestamp. |

---

### 3.5 `character_relationships`
Maintains persistent 5-dimensional relationship metrics between a character and user.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `character_id` | `TEXT` | `NOT NULL` | Part of composite primary key. |
| `user_id` | `TEXT` | `NOT NULL` | Part of composite primary key. |
| `relationship_score` | `REAL` | `NOT NULL` | Overall score from `0.0` to `1.0`. |
| `trust` | `INTEGER` | `DEFAULT 20` | Trust score (0–100). |
| `familiarity` | `INTEGER` | `DEFAULT 10` | Familiarity score (0–100). |
| `affection` | `INTEGER` | `DEFAULT 15` | Affection score (0–100). |
| `respect` | `INTEGER` | `DEFAULT 30` | Respect score (0–100). |
| `tension` | `INTEGER` | `DEFAULT 0` | Tension score (0–100). |
| `milestones` | `TEXT` | `DEFAULT '[]'` | JSON array of unlocked relationship milestones. |
| `total_sessions` | `INTEGER` | `NOT NULL` | Count of completed calls. |
| `last_session_at` | `TIMESTAMP` | `NULLABLE` | Last completed session timestamp. |
| `created_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Creation timestamp. |
| `updated_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Last updated timestamp. |

---

## 4. Deletion & Cascading Behavior

### Soft Deletion (Bin)
- Soft deletion executes `UPDATE characters SET deleted_at = CURRENT_TIMESTAMP WHERE id = ?;`.
- Associated memories, relationships, and past sessions remain completely preserved in the database.
- Characters in the Bin are excluded from standard API listings and cannot enter new calls.

### Permanent Deletion & Empty Bin
- Permanent deletion cascades across all dependent tables:
  ```sql
  DELETE FROM character_memories WHERE character_id = ?;
  DELETE FROM character_relationships WHERE character_id = ?;
  DELETE FROM conversation_sessions WHERE character_id = ?;
  DELETE FROM characters WHERE id = ?;
  ```
- `DELETE /characters/bin` invokes this cascading cleanup across every soft-deleted character.

---

## 5. Automatic Migrations & Upgrades

The SQLite repositories use programmatic column additions guarded by exception handling:
- New columns such as `deleted_at`, `trust`, `familiarity`, `affection`, `respect`, `tension`, and `milestones` are applied via `ALTER TABLE ADD COLUMN` inside repository initialization.
- This guarantees that databases created in earlier milestones seamlessly upgrade to the latest schema without requiring external migration binaries.

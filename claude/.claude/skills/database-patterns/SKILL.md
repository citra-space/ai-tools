---
name: database-patterns
description: Database and migration patterns. Use when creating models, writing migrations, or working with SQLAlchemy. Keywords: database, migration, alembic, sqlalchemy, orm, model, postgres.
allowed-tools: Bash, Read, Edit, Write, Glob, Grep, WebFetch, WebSearch, TodoWrite, NotebookEdit
---

# Database Patterns

<!-- TODO: Replace all example paths, table names, and class names with your
     project's actual structure. The patterns below assume Python with
     SQLAlchemy ORM, Alembic migrations, and PostgreSQL. -->

## When to Use
- Creating new database models
- Writing migrations
- Working with SQLAlchemy ORM
- Database queries and operations

## ORM Model Pattern

<!-- TODO: Replace `yourapp/models/` with your actual models directory. -->

Create in `yourapp/models/<domain>/<name>_orm.py`:

```python
from sqlalchemy import UUID, DateTime, Float, Integer, String, text
from sqlalchemy.orm import mapped_column, relationship

from yourapp.models.base import BaseORM

class ItemORM(BaseORM):
    __tablename__ = "item"

    id = mapped_column(UUID, primary_key=True, nullable=False)
    name = mapped_column(String, nullable=True)
    status = mapped_column(String, nullable=False, server_default="active")
    created_at = mapped_column(DateTime, nullable=False)

    # Relationships
    tags = relationship(
        "TagORM",
        back_populates="item",
        lazy="noload",
    )
```

## Model Registration Checklist

<!-- TODO: Adjust to match your project's model registration pattern. -->

1. Create model in `yourapp/models/<domain>/<name>_orm.py`
2. Export in `yourapp/models/<domain>/__init__.py`:
   ```python
   from .<name>_orm import ItemORM
   ```
3. Import in `yourapp/models/__init__.py`:
   ```python
   from .<domain> import ItemORM  # Required for Alembic autogenerate
   ```

## Migration Workflow

<!-- TODO: Replace with your project's migration commands (e.g., scripts or
     direct alembic commands). -->

```bash
# Create migration
alembic revision --autogenerate -m "add status column"

# Review generated file in alembic/versions/
#   - Check upgrade() and downgrade()
#   - Verify column types and defaults
#   - Consider data migration needs

# Apply migration
alembic upgrade head

# Rollback if needed
alembic downgrade -1
```

## Migration File Pattern

```python
"""add status column to item

Revision ID: abc123
"""
from alembic import op
import sqlalchemy as sa

def upgrade():
    op.add_column(
        'item',
        sa.Column('status', sa.String(), server_default='active', nullable=False)
    )
    op.create_index('ix_item_status', 'item', ['status'])

def downgrade():
    op.drop_index('ix_item_status', 'item')
    op.drop_column('item', 'status')
```

## Key Tables

<!-- TODO: Replace with your project's actual tables and their purposes. -->

| Table | Purpose | Notes |
|-------|---------|-------|
| `item` | Core entity | UUID PK |
| `tag` | Item tags | FK to item |
| `user` | User accounts | |
| `audit_log` | Change history | Append-only |

## Common Queries

```python
# Get with relationship loaded
stmt = (
    select(ItemORM)
    .options(selectinload(ItemORM.tags))
    .where(ItemORM.id == item_id)
)
result = session.execute(stmt).scalar_one_or_none()

# Pagination
stmt = (
    select(ItemORM)
    .order_by(ItemORM.name)
    .offset(offset)
    .limit(limit)
)
```

## Anti-Patterns

- ❌ Raw SQL without parameterization
- ❌ N+1 queries (use selectinload/joinedload)
- ❌ Forgetting to export in `__init__.py` (Alembic won't detect the model)
- ❌ Manual migrations without autogenerate review
- ❌ Dropping columns without data backup consideration
- ❌ Model changes without a corresponding migration

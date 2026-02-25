---
name: api-patterns
description: API development patterns. Use when writing API endpoints, services, Pydantic models, or CRUD operations. Keywords: fastapi, endpoint, route, api, pydantic, crud, router.
allowed-tools: Bash, Read, Edit, Write, Glob, Grep, WebFetch, WebSearch, TodoWrite, NotebookEdit
---

# API Patterns

<!-- TODO: Replace all example paths and class names with your project's actual
     structure. The patterns below assume a Python FastAPI project with
     SQLAlchemy ORM, but the structure applies to any layered API. -->

## When to Use
- Creating new API endpoints
- Working with Pydantic schemas
- Writing CRUD operations
- Implementing service layer code

## Router Structure

<!-- TODO: Replace `yourapp/api/routes/` with your actual route directory. -->

Create routers in `yourapp/api/routes/<name>_router.py`:

```python
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.exc import SQLAlchemyError

from yourapp.schemas.<domain> import RequestSchema, ResponseSchema

ROUTER = APIRouter(prefix="/<name>", tags=["<name>"])

@ROUTER.get("/{id}", response_model=ResponseSchema)
def get_item(
    id: UUID,
    # TODO: Add your authentication dependency here
    # user = Depends(get_current_user),
):
    try:
        result = crud.get(id)
        if not result:
            raise HTTPException(status_code=404, detail="Not found")
        return result
    except SQLAlchemyError as e:
        raise HTTPException(status_code=500, detail=str(e))
```

## Pydantic Schemas

<!-- TODO: Replace `yourapp/schemas/` with your actual schema directory. -->

Create in `yourapp/schemas/<domain>/<name>.py`:

```python
from pydantic import ConfigDict, field_validator
from yourapp.schemas.base import BaseSchema

class ItemCreate(BaseSchema):
    name: str
    value: int | None = None

    @field_validator('name')
    @classmethod
    def validate_name(cls, v: str) -> str:
        if not v.strip():
            raise ValueError('Name cannot be empty')
        return v.strip()

class ItemResponse(BaseSchema):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    name: str
    created_at: datetime
```

## CRUD Operations

<!-- TODO: Replace `yourapp/crud/` with your actual CRUD directory. -->

Create in `yourapp/crud/<domain>/<name>_crud.py`:

```python
from yourapp.models.<domain> import ItemORM

class ItemCRUD:
    def get(self, id: UUID) -> ItemORM | None:
        with get_session() as session:
            return session.get(ItemORM, id)

    def create(self, data: ItemCreate) -> ItemORM:
        with get_session() as session:
            item = ItemORM(**data.model_dump())
            session.add(item)
            session.commit()
            session.refresh(item)
            return item
```

## Registration Checklist

<!-- TODO: Adjust to match your project's module registration pattern. -->

1. Schema in `yourapp/schemas/<domain>/` + export in `__init__.py`
2. CRUD in `yourapp/crud/<domain>/` + export in `__init__.py`
3. Router in `yourapp/api/routes/<name>_router.py`
4. Import router in `yourapp/api/app.py`

## Security: Access Control

<!-- TODO: Replace with your project's authentication and authorization patterns.
     The example below uses a dependency-injection approach common in FastAPI. -->

Every endpoint that returns or modifies data **must** verify the caller has
appropriate permissions. Never expose data without authorization checks.

### Correct pattern — authenticated and authorized

```python
@ROUTER.get("/items")
def list_items(user = Depends(get_current_user)):
    return crud.list_for_user(user)
```

### Wrong pattern — no access control

```python
@ROUTER.get("/items")
def list_items():
    return crud.list_all()  # Exposes all data to unauthenticated callers
```

## Anti-Patterns

- ❌ Business logic in route handlers (move to service/CRUD layer)
- ❌ Returning ORM models directly from endpoints (use response schemas)
- ❌ Catching generic `Exception` instead of specific exceptions
- ❌ Missing authentication or authorization checks
- ❌ Unfiltered queries that expose data beyond the user's access level

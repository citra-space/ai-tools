---
name: testing-patterns
description: Testing patterns for Python and React. Use when writing tests, fixtures, or debugging failures. Keywords: test, pytest, playwright, mock, fixture, coverage.
allowed-tools: Bash, Read, Edit, Write, Glob, Grep, WebFetch, WebSearch, TodoWrite, NotebookEdit
---

# Testing Patterns

<!-- TODO: Replace all example paths, class names, and test commands with your
     project's actual structure. The patterns below assume Python pytest for
     backend and Playwright for frontend E2E tests. -->

## When to Use
- Writing new tests
- Creating test fixtures
- Debugging test failures
- Understanding test structure

## Python Test Structure

<!-- TODO: Replace with your project's actual test directory layout. -->

Tests in `tests/` mirror source structure:

```
tests/
├── conftest.py           # Shared fixtures
├── api/
│   ├── test_items_router.py
│   └── test_middleware.py
├── crud/
│   └── test_items_crud.py
├── schemas/
│   └── test_item_schemas.py
└── services/
    └── test_item_service.py
```

## Python Test Pattern

```python
import pytest
from unittest.mock import AsyncMock, MagicMock

@pytest.fixture
def mock_db():
    return MagicMock()

@pytest.fixture
def item_data():
    return ItemCreate(
        name="Test Item",
        value=42,
    )

class TestItemService:
    async def test_create_item_success(self, mock_db, item_data):
        # Arrange
        service = ItemService(db=mock_db)

        # Act
        result = await service.create(item_data)

        # Assert
        assert result.name == "Test Item"
        mock_db.add.assert_called_once()
        mock_db.commit.assert_called_once()

    async def test_create_item_duplicate_fails(self, mock_db, item_data):
        # Arrange
        mock_db.add.side_effect = IntegrityError(...)
        service = ItemService(db=mock_db)

        # Act & Assert
        with pytest.raises(DuplicateError):
            await service.create(item_data)
```

## API Test Pattern

```python
from fastapi.testclient import TestClient

@pytest.fixture
def client():
    app = create_app()
    return TestClient(app)

def test_get_item_success(client, mock_auth):
    response = client.get("/items/123")
    assert response.status_code == 200
    assert response.json()["id"] == "123"

def test_get_item_not_found(client, mock_auth):
    response = client.get("/items/nonexistent")
    assert response.status_code == 404
```

## Frontend E2E Tests (Playwright)

<!-- TODO: Replace with your project's actual E2E test directory and examples. -->

Tests in `frontend/tests/e2e/`:

```typescript
import { test, expect } from '@playwright/test';

test.describe('Items Page', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/items');
  });

  test('displays item list', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Items' })).toBeVisible();
    await expect(page.getByTestId('item-list')).toBeVisible();
  });

  test('can filter by name', async ({ page }) => {
    await page.getByPlaceholder('Search').fill('Widget');
    await expect(page.getByText('Widget Pro')).toBeVisible();
  });
});
```

## Running Tests

<!-- TODO: Replace with your project's actual test commands. -->

```bash
# Python
pytest                           # Full suite with coverage
pytest tests/api/ -v             # Specific directory
pytest -k "test_item"            # Pattern match
pytest --no-cov                  # Skip coverage (faster)

# Frontend E2E
cd frontend
npx playwright test              # Headless
npx playwright test --headed     # With browser
npx playwright test --ui         # Interactive UI
```

## Test Markers

<!-- TODO: Add your project's custom test markers. -->

```python
@pytest.mark.requires_docker
def test_with_real_db():
    ...

@pytest.mark.integration
def test_full_flow():
    ...
```

## Anti-Patterns

- ❌ Testing implementation details (test behavior, not internals)
- ❌ Mocking what you don't own (wrap third-party code first)
- ❌ Tests without assertions
- ❌ Shared mutable state between tests
- ❌ Flaky tests that depend on timing or external services

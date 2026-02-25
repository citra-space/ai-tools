---
applyTo: "**"
excludeAgent: "code-review"
---

# Coding Agent Instructions

## Investigation Guide (Where to Look)

<!-- TODO: Replace the subsections below with your project's actual directory
     structure. Add or remove categories as needed. For each area, list the
     relevant directories and a short description of what lives there.

     Example entry:
       ### API Bugs
       - `src/api/routes/` -- route handlers and request validation
       - `src/services/` -- business logic
-->

### [Area 1] Bugs
- `path/to/relevant/directory/` -- what lives here

### [Area 2] Bugs
- `path/to/relevant/directory/` -- what lives here

## Security Checklist

<!-- TODO: List the security patterns that must be preserved in your codebase.
     Examples below -- replace with your own. -->

Preserve (or add) these patterns when making changes:

- **Authorization enforcement**: Every route handler must verify the caller has appropriate permissions before proceeding.
- **Resource ownership**: Mutation operations (update, delete) must verify the requesting user owns the resource.
- **Input sanitization**: Validate and sanitize all user-provided input, especially file uploads and free-text fields.
- **SQL injection prevention**: Use parameterized queries exclusively. Never concatenate user input into SQL strings.
- **Token handling**: Never store or return plaintext secrets after creation. Never log tokens in error messages.

## Common Bug Patterns / Anti-Patterns

<!-- TODO: Document the recurring mistakes specific to your codebase. -->

### Backend
- Business logic in route handlers instead of the service/CRUD layer
- Returning ORM models directly from endpoints (use response schemas)
- Catching generic `Exception` instead of specific exceptions
- N+1 queries (use eager loading)

### Frontend
- Missing loading/error states in components
- Using `any` type instead of proper interfaces
- Creating barrel `index.ts` files that re-export from other files -- this defeats code-splitting and lazy loading; import directly from source files instead
- Using raw `useEffect` for data fetching, derived state, or event handling -- use TanStack Query for API data, compute derived state inline or with `useMemo`, use event handlers for user interactions
- Inline `useEffect` that should be extracted to a custom hook -- when `useEffect` is necessary (subscriptions, external system sync), extract it into a named custom hook

### Database
- Model changes without a corresponding migration
- Raw SQL without parameterization

## Key Conventions

<!-- TODO: Replace with your project's conventions. -->

- 120-character line length
- Type hints required for all public functions (Python)
- Never commit secret files (`.env`, credentials, etc.)
- Model changes require database migrations

## Testing

- Run backend tests: `pytest tests/<relevant>/ --no-cov`
- Run all backend tests with coverage: `pytest`
- Check frontend type errors: `cd frontend && npm run build`
- Run frontend linting: `cd frontend && npm run lint`

## Pre-Commit Hooks

<!-- TODO: List the hooks configured in your .pre-commit-config.yaml -->

These hooks run automatically on commit. If a hook modifies files, stage the changes and commit again.

- **Python**: isort, black, mypy, flake8
- **Frontend**: biome-check, TypeScript type check (`tsc --noEmit`)
- **General**: check-added-large-files, check-yaml, trailing-whitespace, end-of-file-fixer

Do not use `--no-verify` to skip hooks.

## Fix Workflow

1. Investigate the bug and identify the root cause
2. Implement the fix following the patterns above
3. Run relevant tests
4. Commit changes (pre-commit hooks will run automatically; if they modify files, stage and commit again)
5. Push the branch and open a PR targeting the default branch

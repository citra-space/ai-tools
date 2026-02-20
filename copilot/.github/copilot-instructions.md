# GitHub Copilot Repository Context

<!-- Shared context for all Copilot features (Chat, code review, coding agent).
     Agent-specific instructions live in .github/instructions/:
       - coding-agent.instructions.md  (coding agent only)
       - code-review.instructions.md   (code review only) -->

## Repo Context

<!-- TODO: Customize this section to describe YOUR repository's structure.
     The example below assumes a Python + Node.js monorepo. Adjust the
     directories, frameworks, and tools to match your project. -->

Example monorepo with these main areas:

- **`backend/`** — Python/FastAPI backend (SQLAlchemy ORM, Alembic migrations)
- **`frontend/`** — TypeScript/React frontend (Vite, React Router)
- **`alembic/`** — Database migration versions in `alembic/versions/`
- **`infra/`** — Infrastructure-as-code (Terraform / OpenTofu)

## What's Already Automated

Do not comment on formatting, style, linting, type annotations, or import ordering — these are enforced by CI and pre-commit. Skip lockfiles and generated code entirely.

<!-- TODO: Update this table to list YOUR project's automated tooling.
     Each row should represent a tool that runs in pre-commit or CI so
     that Copilot knows not to duplicate those checks. -->

These tools run in pre-commit hooks or CI. Do not duplicate their checks:

| Tool | Scope | Runs In |
|------|-------|---------|
| Black | Python formatting | pre-commit |
| isort | Python import sorting | pre-commit |
| flake8 | Python linting | pre-commit, CI |
| mypy | Python type checking | pre-commit, CI |
| Biome | TypeScript/JS formatting & linting | pre-commit |
| tsc | TypeScript compilation | pre-commit |

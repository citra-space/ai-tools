# CLAUDE.md

<!-- This file provides guidance to Claude Code (claude.ai/code) when working
     with your repository. Place it at the root of your repo.
     See: https://docs.anthropic.com/en/docs/claude-code/memory#claudemd -->

## Development Environment Setup

<!-- TODO: Replace with your project's setup commands. -->

```bash
python3 -m venv venv
source venv/bin/activate
pip install ".[dev]"
pre-commit install
```

## Common Development Commands

### Testing

```bash
# Run all tests with coverage
pytest

# Run tests without coverage
pytest --no-cov

# Run specific test file
pytest tests/path/to/test_file.py
```

### Code Quality

```bash
# Format code
black src/

# Sort imports
isort src/

# Type checking
mypy src/

# Linting
flake8 src/
```

## Architecture Overview

<!-- TODO: Describe your project's high-level architecture so Claude
     understands how the pieces fit together. Example below. -->

**Project Name** is a [brief description].

### Backend Structure

- **API Server**: `backend/api/` -- route handlers, middleware, authentication
- **Database Layer**: `backend/models/` -- ORM models; `backend/crud/` -- queries
- **Services**: `backend/services/` -- business logic

### Frontend Structure

- **React + TypeScript**: `frontend/src/` -- Vite-based SPA
- **Features**: `frontend/src/features/` -- domain-specific modules

## Important Instructions

### General code quality

1. Only add comments to code where its function is not immediately obvious
2. Emphasize code readability/simplicity over complexity/being clever

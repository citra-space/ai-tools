# AI Bug Fix Tools

Automated bug fix workflows for GitHub repositories using **GitHub Copilot Coding Agent** and **Claude Code** (via Anthropic's GitHub App). Each tool is independent -- adopt one or both.

Both tools follow the same pattern: a team member files a bug report issue, triggers AI analysis, and the AI investigates the codebase, implements a fix, and opens a pull request for human review.

## How It Works

### Claude Code: Plan-Then-Fix Pipeline

```
Bug report filed ──> "Generate AI plan" checkbox checked
                              │
                     Claude analyzes codebase,
                     writes investigation plan
                              │
                     Plan appended to issue
                     description for review
                              │
                     Human reviews / edits plan
                              │
                     "Proceed with AI fix" checkbox checked
                              │
                     Claude implements fix
                     following the approved plan
                              │
                     Branch created, PR opened
                              │
                     Human reviews & merges
```

### Copilot Coding Agent

```
Bug report filed ──> Issue assigned to Copilot ──> AI analyzes issue
                                                        │
                                               Branch created, fix
                                               implemented, PR opened
                                                        │
                                               Human reviews & merges
```

### PR Follow-up Fixes (Claude)

```
Reviewer tests PR locally ──> Posts /claude-fix comment ──> Claude reads feedback
                                                                    │
                                                           Implements follow-up fix,
                                                           pushes to existing PR branch
                                                                    │
                                                           Reviewer re-reviews changes
```

## Repository Structure

```
ai-tools/
├── README.md                                    # You are here
├── copilot/                                     # GitHub Copilot Coding Agent
│   └── .github/
│       ├── copilot-instructions.md              # Shared Copilot context
│       ├── instructions/
│       │   ├── coding-agent.instructions.md     # Agent-specific guidance
│       │   └── code-review.instructions.md      # PR review guidance
│       ├── workflows/
│       │   └── copilot-setup-steps.yml          # Environment setup workflow
│       └── ISSUE_TEMPLATE/
│           └── bug_report.md                    # Bug template (Copilot)
└── claude/                                      # Claude Code (Anthropic)
    ├── CLAUDE.md                                # Example project context file
    ├── .claude/
    │   └── skills/
    │       ├── bug-fix/
    │       │   └── SKILL.md                     # Bug investigation skill
    │       ├── api-patterns/
    │       │   └── SKILL.md                     # API endpoint patterns
    │       ├── react-patterns/
    │       │   └── SKILL.md                     # React component patterns
    │       ├── database-patterns/
    │       │   └── SKILL.md                     # Database/migration patterns
    │       └── testing-patterns/
    │           └── SKILL.md                     # Testing patterns
    └── .github/
        ├── workflows/
        │   ├── claude-bug-plan.yml              # Planning workflow (phase 1)
        │   ├── claude-bug-fix.yml               # Fix workflow (phase 2)
        │   └── claude-pr-followup.yml           # PR follow-up workflow
        ├── scripts/
        │   └── send-pr-review-alert.sh          # Slack notification (optional)
        └── ISSUE_TEMPLATE/
            └── bug_report.md                    # Bug template with AI plan checkbox
```

## Prerequisites

### For Copilot Coding Agent

- **GitHub Copilot subscription** -- one of:
  - Copilot Pro, Pro+
  - Copilot Business or Enterprise (organizations)
- **Copilot Coding Agent enabled** in your organization/repo settings
  - Organization: Settings > Copilot > Policies > enable "Coding agent"
  - Repository: Settings > Copilot > enable coding agent features
- A GitHub Actions runner (see [Larger Runners Setup](#github-larger-runners-setup) below, or use `ubuntu-latest`)

### For Claude Code

- **Claude GitHub App** installed on your repository ([install here](https://github.com/apps/claude))
- **Anthropic API key** from [platform.anthropic.com](https://platform.anthropic.com)
- A GitHub Actions runner (see [Larger Runners Setup](#github-larger-runners-setup) below, or use `ubuntu-latest`)

### General

- A repository with an automated code quality setup (pre-commit hooks, linters, test suite)
- The examples in this repo assume a **Python + Node.js** stack. Adjust for your own toolchain.

## Setup: Copilot Coding Agent

### 1. Copy files into your repository

Copy the contents of `copilot/.github/` into your repository's `.github/` directory:

```bash
cp -r copilot/.github/* <your-repo>/.github/
```

Your repo should now have:
- `.github/copilot-instructions.md`
- `.github/instructions/coding-agent.instructions.md`
- `.github/instructions/code-review.instructions.md`
- `.github/workflows/copilot-setup-steps.yml`
- `.github/ISSUE_TEMPLATE/bug_report.md`

### 2. Customize the instruction files

Each file contains `<!-- TODO: customize -->` comments marking sections to replace with your project's specifics.

**`copilot-instructions.md`** -- Shared context for all Copilot features:
- Update the repo context section with your project's directory structure and tech stack
- Update the "What's Already Automated" table with your linters, formatters, and CI tools

**`coding-agent.instructions.md`** -- Instructions only for the coding agent:
- Fill in the Investigation Guide with your actual file paths
- Add your Security Checklist patterns
- Document your Common Bug Patterns / Anti-Patterns
- List your Key Conventions and Pre-Commit Hooks

**`code-review.instructions.md`** -- Instructions only for Copilot PR reviews:
- The Tone/Behavior and Review Priorities sections are ready to use
- Add domain-specific review checks in the "Specific Situations to Flag" section

### 3. Configure the setup workflow

Edit `.github/workflows/copilot-setup-steps.yml`:
- Update the `runs-on` value to your runner label (or keep `ubuntu-latest`)
- Adjust the Python/Node setup steps to match your project's toolchain
- Add or remove language setup steps as needed

### 4. Enable Copilot coding agent

1. Go to your repository's Settings > Copilot
2. Enable the coding agent feature
3. Ensure the `copilot-setup-steps.yml` workflow is on your default branch

### 5. Use it

1. Create a new issue using the "Bug Report" template
2. Fill in the bug details thoroughly
3. Assign the issue to Copilot in the issue (top right).
4. Before assigning, choose the "Auto" dropdown and select the desired AI model to use. Note: Sometimes this won't show and you'll need to refresh the page a time or two to see it (preview feature at time of writing)
5. Copilot will create a branch, implement a fix, and open a PR. Note: You'll need to give permission to run checks and also set from draft to ready for review at the time of writing.

## Setup: Claude Code

### 1. Install the Claude GitHub App

Go to [github.com/apps/claude](https://github.com/apps/claude) and install it on your repository. Grant it read/write access to contents, issues, and pull requests.

### 2. Add secrets and variables

In your repository's Settings > Secrets and variables > Actions:

- **Secret**: `ANTHROPIC_API_KEY` -- your Anthropic API key
- **Variable** (optional): `SLACK_AI_PR_WEBHOOK_URL` -- Slack incoming webhook URL for PR notifications

### 3. Create GitHub labels

Create these labels in your repository (Settings > Labels):

| Label | Color | Description |
|-------|-------|-------------|
| `ai-planning` | Yellow (`#FBCA04`) | AI is currently generating a plan |
| `ai-plan-ready` | Purple (`#6F42C1`) | Plan is ready for human review |
| `ai-processing` | Yellow (`#FBCA04`) | AI is currently implementing the fix |
| `ai-resolved` | Green (`#0E8A16`) | AI has created a PR for this issue |
| `ai-failed` | Red (`#D93F0B`) | AI was unable to resolve this issue |
| `ai-needs-info` | Blue (`#0075CA`) | AI needs clarification before proceeding |
| `ai-follow-up-processing` | Yellow (`#FBCA04`) | AI is processing a PR follow-up fix |

### 4. Copy files into your repository

```bash
# Workflows, script, and issue template
cp -r claude/.github/* <your-repo>/.github/

# Claude project context
cp claude/CLAUDE.md <your-repo>/CLAUDE.md

# Claude skills (all 5)
cp -r claude/.claude <your-repo>/.claude
```

Your repo should now have:
- `.github/workflows/claude-bug-plan.yml` (planning phase)
- `.github/workflows/claude-bug-fix.yml` (implementation phase)
- `.github/workflows/claude-pr-followup.yml` (PR follow-up fixes)
- `.github/ISSUE_TEMPLATE/bug_report.md`
- `.github/scripts/send-pr-review-alert.sh`
- `CLAUDE.md`
- `.claude/skills/bug-fix/SKILL.md`
- `.claude/skills/api-patterns/SKILL.md`
- `.claude/skills/react-patterns/SKILL.md`
- `.claude/skills/database-patterns/SKILL.md`
- `.claude/skills/testing-patterns/SKILL.md`

### 5. Customize the files

**`CLAUDE.md`** (repo root) -- Project context for Claude:
- Fill in your development environment setup commands
- Document your common dev commands (testing, code quality, etc.)
- Describe your architecture so Claude understands the codebase

**`.claude/skills/bug-fix/SKILL.md`** -- Bug investigation patterns:
- Fill in the Investigation Guide with your actual file paths
- Add your Security Checklist patterns
- Document Common Bug Patterns and Key Conventions

**`.claude/skills/api-patterns/SKILL.md`** -- API endpoint patterns:
- Replace example paths with your actual route, schema, and CRUD directories
- Add your authentication and authorization patterns
- Document your registration checklist

**`.claude/skills/react-patterns/SKILL.md`** -- React component patterns:
- Replace feature module structure with your actual directory layout
- Add your project's component, hook, and API client patterns
- The useEffect guidelines and anti-patterns are ready to use

**`.claude/skills/database-patterns/SKILL.md`** -- Database and migration patterns:
- Replace example paths with your actual model directory
- Add your key tables and their purposes
- Update migration commands to match your setup

**`.claude/skills/testing-patterns/SKILL.md`** -- Testing patterns:
- Replace test directory layout with your actual structure
- Add your test fixtures and markers
- Update test commands

**Workflow files** (`claude-bug-plan.yml`, `claude-bug-fix.yml`, `claude-pr-followup.yml`):
- Update the `runs-on` value to your runner label (or keep `ubuntu-latest`)
- Update the `ref: main` line to your default/development branch name
- Adjust the Python/Node setup steps to match your toolchain

### 6. Use it: Plan-then-fix pipeline

1. Create a new issue using the "Bug Report" template
2. Fill in the bug details thoroughly
3. Check the **"Generate AI plan for this bug"** checkbox
4. The planning workflow triggers automatically -- Claude will:
   - Add the `ai-planning` label
   - Investigate the codebase and trace the root cause
   - Append an investigation plan to the issue description
   - Add a "Proceed with AI fix" checkbox below the plan
   - Label the issue `ai-plan-ready`
5. **Review the plan** in the issue description. You can edit it directly if needed.
6. When satisfied, check the **"Proceed with AI fix"** checkbox
7. The fix workflow triggers -- Claude will:
   - Follow the approved plan as its implementation guide
   - Implement the fix and open a PR
   - Label the issue `ai-resolved`
   - Send a Slack notification (if configured)
8. If Claude can't resolve it, the issue gets labeled `ai-failed` with a link to the workflow run
9. If Claude needs more info, it posts questions and labels the issue `ai-needs-info`

### 7. Use it: PR follow-up fixes

After the initial fix PR is open and you've tested it locally:

1. Post a comment on the PR starting with `/claude-fix` followed by what needs to change:
   ```
   /claude-fix The validation is still allowing empty strings.
   Please add a trim() check before the length validation.
   ```
2. Claude will:
   - React to your comment with a rocket emoji
   - Add the `ai-follow-up-processing` label
   - Post a comment with a link to the workflow run
   - Read the PR diff and your fix request
   - Implement the changes and push to the existing PR branch
3. Review the updated PR

You can post multiple `/claude-fix` comments as needed. Each one triggers a new follow-up run.

## Skills: Giving Claude Better Context

Skills are markdown files that provide Claude with detailed knowledge about your codebase patterns. Each skill focuses on a specific area and includes examples, anti-patterns, and conventions.

The workflows instruct Claude to read **all skill files** before starting work, giving it comprehensive context about your project's patterns and conventions.

| Skill | Purpose | Key sections |
|-------|---------|-------------|
| `bug-fix` | Investigation and debugging | Where to look, security checklist, common anti-patterns |
| `api-patterns` | API endpoint development | Router structure, schemas, CRUD ops, auth patterns |
| `react-patterns` | React frontend development | Components, hooks, queries, useEffect guidelines |
| `database-patterns` | Database and migrations | ORM models, migration workflow, common queries |
| `testing-patterns` | Test writing and debugging | Test structure, fixtures, markers, E2E patterns |

To add a new skill, create a directory under `.claude/skills/<name>/` with a `SKILL.md` file following the same frontmatter format, then add a reference to it in the workflow prompts.

## Example Stack Assumptions

The template files assume a Python + Node.js monorepo with:

- **Python**: managed via `pip install '.[dev]'` with a `pyproject.toml`
- **Node.js**: managed via `npm ci` with a `package-lock.json`
- **Pre-commit hooks**: black, isort, mypy, flake8 (Python); biome, tsc (TypeScript)
- **Database**: SQLAlchemy + Alembic migrations

If your stack differs, update the environment setup steps in the workflow files and the command examples in the instruction/skill files. The workflow logic (labels, checkbox trigger, PR lifecycle, error handling) is stack-agnostic.

## Customization Guide

### What to put where

| File | Purpose | Key sections to customize |
|------|---------|--------------------------|
| `copilot-instructions.md` | Shared context for all Copilot features | Repo structure, automated tools |
| `coding-agent.instructions.md` | Coding agent behavior | File paths, security rules, conventions |
| `code-review.instructions.md` | PR review behavior | Domain-specific review checks |
| `CLAUDE.md` | Claude's project understanding | Setup commands, architecture, conventions |
| `bug-fix/SKILL.md` | Bug investigation patterns | File paths, security rules, anti-patterns |
| `api-patterns/SKILL.md` | API development patterns | Routes, schemas, CRUD, auth |
| `react-patterns/SKILL.md` | Frontend patterns | Components, hooks, queries, useEffect |
| `database-patterns/SKILL.md` | Database patterns | Models, migrations, queries |
| `testing-patterns/SKILL.md` | Testing patterns | Test structure, fixtures, commands |

### Tips for effective instructions

- **Be specific about file paths.** AI agents navigate your codebase by reading files. Telling them exactly where to look (e.g., `backend/api/routes/` for route handlers) saves significant time.
- **Document security patterns.** Both tools will follow security rules if you spell them out. List the authorization checks, input validation, and data handling patterns that must be preserved.
- **List what's automated.** If you have linters, formatters, or CI checks, tell the AI so it doesn't waste time duplicating those checks or commenting on formatting in reviews.
- **Keep skills current.** Update skill files when your project structure or conventions change. Outdated instructions lead to incorrect fixes.
- **Edit the plan before proceeding.** The plan-then-fix pipeline lets you course-correct before any code is written. Use this to add context, remove incorrect assumptions, or adjust the approach.

## GitHub Larger Runners Setup

GitHub Larger Runners provide more CPU, memory, and disk than the default `ubuntu-latest` runners. This is recommended for AI bug fix workflows since the agents may need to install dependencies, run tests, and perform complex code analysis.

### Setup steps

1. **Navigate to your organization settings**
   - Go to your GitHub organization > Settings > Actions > Runner groups

2. **Create a runner group** (optional, for access control)
   - Click "New runner group"
   - Name it (e.g., "AI Issue Workers")
   - Select which repositories can use it

3. **Add a Larger Runner**
   - Go to Settings > Actions > Runners > New runner > "New GitHub-hosted runner"
   - Configure the runner:
     - **Name/Label**: e.g., `AI-Project-Issue-Worker`
     - **Image**: Ubuntu (latest)
     - **Size**: 4-core, 16GB RAM recommended (adjust based on your project size)
   - Assign it to your runner group

4. **Update workflow files**
   - Replace `runs-on: ubuntu-latest` with `runs-on: AI-Project-Issue-Worker` (or whatever label you chose)

### Cost considerations

Larger Runners are billed per-minute at a higher rate than standard runners. The AI bug fix workflows typically run for 5-30 minutes depending on issue complexity. See [GitHub's pricing page](https://docs.github.com/en/billing/managing-billing-for-your-products/managing-billing-for-github-actions/about-billing-for-github-actions) for current rates.

Using `ubuntu-latest` works for smaller projects or testing but may hit time or resource limits on larger codebases.

## Using Both Tools Together

You can use Copilot and Claude on the same repository. They use separate issue templates and trigger mechanisms, so they operate independently:

- **Copilot Coding Agent**: Triggered by assigning an issue to Copilot.
- **Claude Code**: Triggered by the "Generate AI plan" checkbox in the Claude bug report template, followed by the "Proceed with AI fix" checkbox after plan review.
- **Claude PR Follow-up**: Triggered by `/claude-fix` comments on any PR.

To avoid both tools working on the same issue simultaneously, you can:
- Use Copilot for some issues and Claude for others by only checking the checkbox for Claude-targeted issues, and only assigning Copilot for Copilot-targeted issues
- Disable one workflow and keep the other
- Add additional label guards to prevent overlap

## License

MIT

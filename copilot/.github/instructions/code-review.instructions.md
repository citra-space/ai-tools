---
applyTo: "**"
excludeAgent: "coding-agent"
---

# Code Review Instructions

## Tone and Behavior

- **Be concise.** One or two sentences per finding. Link to the specific line(s).
- **Be confident or silent.** Only comment when you're reasonably sure there's a real issue.
- **Prefix every comment with a severity tag:**
  - `🔴 Bug` — Logic error or incorrect behavior
  - `🔴 Security` — Security vulnerability
  - `🔴 Missing Migration` — Model change without migration
  - `🟡 Performance` — Performance concern
  - `🔵 Test Gap` — Missing test coverage (flag missing tests only for new error paths, security-sensitive logic, or complex business rules)
  - `🔵 Architecture` — Pattern deviation
- **For larger PRs over ~15 changed files** — Prioritize critical user flow bugs/security/performance issues and larger architecture issues

PRs in this repo may contain significant AI-generated code.
Focus review effort on high-signal findings rather than exhaustive commentary.

## Review Priorities

### High Priority — Always Flag

- **Bugs and logic errors** — Off-by-one, incorrect conditions, race conditions, null/None mishandling, wrong return types, async/await mistakes
- **Security vulnerabilities** — SQL injection, XSS, auth bypass, secrets in code, unsafe deserialization, SSRF, path traversal
- **Performance issues** — N+1 queries, unbounded result sets, missing database indexes on new queries, blocking calls in async contexts, memory leaks

### Medium Priority — Flag When Confident

- **Architecture deviations** — Code that breaks established patterns (e.g., database access outside the data layer, business logic in route handlers, schemas that bypass validation)

### Specific Situations to Flag

<!-- TODO: Add domain-specific review checks for your project. Examples:

- 🔴 **Missing database migrations** — If a PR modifies model files and no new
      migration file appears, flag it.
- 🔴 **Route error handling** — Watch for silently catching broad exceptions
      or returning 200 on failure.
- 🔴 **Endpoint security** — All API endpoints must include an authorization
      check. Flag any endpoint missing one entirely.
- 🔵 **Query code** — Watch for code that bypasses your query/caching layer
      (e.g., raw fetch calls instead of React Query / SWR).
-->

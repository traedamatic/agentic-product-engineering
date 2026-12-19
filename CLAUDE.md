# Agentic Product Engineering

AI-driven product development process. Claude works autonomously through phases, human reviews at defined gates.

## Install

This repo is the source of truth. Run `./install.sh` once per machine (and after changes):
- `commands/*.md` + `start-product.md` → `~/.claude/commands/`
- `templates/` → `~/.local/share/agentic-workflow/templates/`
- `project/` (`CLAUDE.md`, `dev-workflow.md` — copied into new projects) + `standards.md` → `~/.local/share/agentic-workflow/project/`
- `project/dev-workflow.md` → `~/.claude/dev-workflow.md` (global default for projects without their own copy)

Installed copies are overwritten on every update — edit the repo, never the copies.
`/update-workflow` pulls this repo and re-runs the installer (it finds the repo via
`~/.local/share/agentic-workflow/REPO`).

## Setup

Bootstrap a new project:

```
/start-product
```

This creates project structure, copies commands and templates. Then available:
- `/challenge-idea` — Phase 0
- `/create-spec` — Phase 1
- `/validate-and-build` — Phase 2
- `/implement` — Phase 3
- `/evolve-spec` — Phase E (add/modify use cases, features, requirements)

## Project Folder Structure

```
project/
├── docs/
│   ├── prd.md                 # Problem, requirements, actors, assumptions
│   ├── invariants.md          # Global invariant list (I1, I2...)
│   ├── furps.md               # Non-functional requirements
│   ├── usecases/
│   │   ├── overview.md        # Table linking to all UCs
│   │   ├── uc-register.md
│   │   ├── uc-create-family.md
│   │   └── ...
│   ├── features/
│   │   ├── overview.md        # Prioritized list + MVP scope
│   │   ├── feat-auth.md
│   │   ├── feat-family-mgmt.md
│   │   └── ...
│   ├── change-requests/        # Request + dialog state across sessions (evolve-spec)
│   ├── impact-reports/         # Archived impact reports from evolve-spec
│   │   └── ...
│   └── specs/                 # Technical specs (API, data model)
│       └── ...
├── contracts/
│   └── schemas.ts             # Zod entity schemas (shared types)
└── CLAUDE.md
```

## Phases + Review Gates

```
Phase 0: Challenge idea        → DIALOG (Human + Claude)   → REVIEW GATE
Phase 1: Create spec           → AUTONOMOUS (Claude)       → REVIEW GATE
Phase 2: Validate + features   → AUTONOMOUS (Claude)       → REVIEW GATE
Phase 3: Implement             → AUTONOMOUS (Claude)       → REVIEW GATE
Phase E: Evolve spec           → DIALOG + AUTONOMOUS        → 2 REVIEW GATES
```

Phases 0-3: 4 review gates. Phase E: 2 review gates (impact report + final spec).
Claude stops at each, human approves before next phase.

## Review Gates

At each gate Claude STOPS and asks the human:

1. Summary of what was created
2. List of documents to review
3. Open questions / decisions only the human can make
4. Explicit question: "Approval to proceed to next phase?"

Claude does NOT proceed to next phase without explicit approval.

## Rules for Claude

- Store documents in `docs/` following folder structure above
- Each use case = separate file in `docs/usecases/`
- Each feature = separate file in `docs/features/`
- Use templates from `~/.local/share/agentic-workflow/templates/`, do not invent your own
- Invariants master list in `docs/invariants.md`, each use case references relevant ones
- Write human-readable — no jargon without explanation
- Collect open questions instead of making assumptions
- In Phase 0: Claude MUST challenge the idea, not just agree
- In Phase 3: TDD — write tests before implementation
- In Phase 3: Follow implementation order from features overview
- In Phase 3: Commit per feature, trunk-based
- In Phase E: Two review gates — impact report before changes, final review after
- In Phase E: NEVER update documents before impact report is approved
- In Phase E: Add changelog entries to every modified document for traceability

## Documents Created

| File | Phase | Description |
|------|-------|-------------|
| `docs/prd.md` | 0 + 1 | Problem description, requirements, actors, assumptions |
| `docs/invariants.md` | 1 + 2 | Global invariant list |
| `docs/usecases/overview.md` | 1 | Use case overview table |
| `docs/usecases/uc-*.md` | 1 | Individual use cases |
| `docs/furps.md` | 2 | Non-functional requirements |
| `docs/features/overview.md` | 2 | Prioritized feature list + MVP scope |
| `docs/features/feat-*.md` | 2 | Individual features |
| `docs/specs/` | 2 | Technical specs |
| `docs/specs/tech-stack.md` | 2 | Approved tech stack (defaults can be challenged) |
| `contracts/schemas.ts` | 2 | Zod entity schemas (shared types) |
| `docs/specs/db-schema.md` | 2 | DB schema + invariant enforcement mapping |
| `src/` | 3 | Application code |
| `tests/` | 3 | Unit, integration, e2e tests |
| `docs/change-requests/` | E | Change requests with status, questions and client answers |
| `docs/impact-reports/` | E | Archived impact analysis reports |

## Tech Stack & Standards

See `standards.md` for full implementation standards including:
- Tech stack (Bun, Elysia, React/HTMX, Kysely, Better Auth, Tailwind)
- Coding guidelines ([traedamatic/init](https://github.com/traedamatic/init))
- Testing strategy (bun test, fast-check, Playwright)
- Git workflow (trunk-based)
- Repo structure (monorepo)
- Environment management (.env, .env.private)

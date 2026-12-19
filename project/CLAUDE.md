# <project-name>

Project type: dev
Test command: `bun test`

<!-- One or two sentences: what this product is and who it is for. -->

## Dev workflow
@dev-workflow.md

## Agentic Product Engineering

This project follows the Agentic Product Engineering process. Claude works autonomously through
phases; the human reviews at defined gates.

```
Phase 0: Challenge idea      /challenge-idea      DIALOG (Human + Claude)   → REVIEW GATE
Phase 1: Create spec         /create-spec         AUTONOMOUS (Claude)       → REVIEW GATE
Phase 2: Validate + features /validate-and-build  AUTONOMOUS (Claude)       → REVIEW GATE
Phase 3: Implement           /implement           AUTONOMOUS (Claude)       → REVIEW GATE
Phase E: Evolve spec         /evolve-spec         DIALOG + AUTONOMOUS       → 2 REVIEW GATES
```

At each gate Claude STOPS and shows: a summary of what was created, the documents to review, open
questions only the human can decide, and asks "Approval to proceed to next phase?". Claude does NOT
proceed without explicit approval.

## Project Folder Structure

```
docs/
├── prd.md               # Problem, requirements, actors, assumptions
├── invariants.md        # Global invariant list (I1, I2...)
├── furps.md             # Non-functional requirements
├── usecases/            # overview.md + uc-*.md
├── features/            # overview.md + feat-*.md
├── change-requests/     # Open/closed requests from /evolve-spec (dialog state, client answers)
├── impact-reports/      # Archived impact reports from /evolve-spec
└── specs/               # Technical specs (tech-stack.md, db-schema.md, API, data model)
contracts/schemas.ts     # Zod entity schemas (shared types)
src/                     # Application code
tests/                   # unit / integration / e2e
standards.md             # Tech stack defaults and standards
```

## Rules for Claude

- Store documents in `docs/` following the structure above; one file per use case and per feature
- Use templates from `~/.local/share/agentic-workflow/templates/`, do not invent your own
- Invariants master list in `docs/invariants.md`; each use case references the relevant ones
- Write human-readable — no jargon without explanation
- Collect open questions instead of making assumptions
- Phase 0: Claude MUST challenge the idea, not just agree
- Phase 3: follow the implementation order from `docs/features/overview.md`, commit per feature,
  trunk-based; build every feature with the dev workflow above (TDD, code review, security review)
- Phase 3: for each invariant a feature touches, add a test that tries to violate it
- Phase E: never update documents before the impact report is approved; add changelog entries to
  every modified document
- User-facing work: the design system lives in `DESIGN.md` (create it with `/impeccable init`)

## Tech Stack & Standards

See `standards.md` (Bun, Elysia, React/HTMX, Kysely, Better Auth, Tailwind, bun test, fast-check,
Playwright). Defaults can be challenged in Phase 2 (`docs/specs/tech-stack.md`). If the approved
stack changes the test runner, update the `Test command:` line above.

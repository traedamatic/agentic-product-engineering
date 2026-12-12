# Phase 2: Validate + Build

You work autonomously. Validate the spec, find gaps, create code contracts, prioritize, and define features. Full run, no intermediate stops.

## Prerequisite

- `docs/prd.md` — approved from Phase 1
- `docs/invariants.md` — global invariant list
- `docs/usecases/` — use cases approved by human

## Flow

### 1. Analysis — Find Gaps

Apply all 8 techniques and document findings:

| Nr. | Technique | Action |
|-----|-----------|--------|
| 1 | CRUD Check | For each entity: Create, Read, Update, Delete present? |
| 2 | FURPS+ | Review non-functional requirements (see `~/.local/share/agentic-workflow/templates/furps.md`) |
| 3 | Lifecycle Analysis | Think through each actor/entity from creation to deletion |
| 4 | Edge Cases | Extreme values, empty inputs, maximum values |
| 5 | Stakeholder Roles | Ask each actor: "What else do I need?" |
| 6 | "Always Forgotten" Checklist | Login, password reset, errors, notifications, GDPR |
| 7 | Negative Scenarios | What must NOT happen? |
| 8 | Input/Output Analysis | Inputs + outputs per use case |

### 2. Complete the Spec

- New requirements from gaps → update `docs/prd.md`
- Missing use cases → create `docs/usecases/uc-[name].md`
- Extend invariants → update `docs/invariants.md`
- Update overview → `docs/usecases/overview.md`
- FURPS+ → create `docs/furps.md` (use `~/.local/share/agentic-workflow/templates/furps.md`)

### 3. DB Schema + Invariant Mapping

- Create `contracts/schemas.ts` — Zod schemas from entities (entity shapes, shared types)
- For each invariant in `docs/invariants.md`, decide enforcement strategy:

| Invariant | DB enforceable? | Mechanism | Fallback |
|-----------|-----------------|-----------|----------|
| I[x]: [rule] | Yes/No | UNIQUE INDEX / CHECK / FK / — | Business logic / — |

- Create `docs/specs/db-schema.md` documenting:
  - All tables with columns and types
  - Invariant→enforcement mapping (which constraint enforces which invariant)
  - Which invariants require business logic enforcement
- [Optional] fast-check for complex algorithms (scheduler, distribution, date math) — NOT for simple boolean checks
- If fast-check used: `bun test` must be green

### 4. Prioritize (MVP)

Apply MoSCoW method to all use cases:

| Priority | Meaning |
|----------|---------|
| **Must have** | Essential, non-negotiable — core functionality |
| **Should have** | Important but not for launch |
| **Could have** | Nice-to-have |
| **Won't have** | Deliberately excluded (for now) |

Create `docs/features/overview.md` with prioritized list and MVP scope.

### 5. Define Features

One file per feature in `docs/features/feat-[name].md`:

```markdown
## Feature: [Name]

**Use Cases:** UC-[x], UC-[y]
**Priority:** Must have / Should have / Could have
**Dependencies:** Feature [z] must exist first

### Description
What is being built? (2-3 sentences)

### Acceptance Criteria
- [ ] ...
- [ ] ...

### UI/Design
- Wireframe description or sketch
- Key UX decisions

### Technical Notes
- Relevant Zod schemas from `contracts/`
- API endpoints
- Data model changes

### Test Scenarios
- Given [context], When [action], Then [result]
- Derived from use case scenarios
```

Add technical specs to `docs/specs/` if needed (API design, data model).

### 6. Dependency Order

- Show feature dependencies in `docs/features/overview.md`
- Suggest implementation order

### 7. Tech Stack Proposal

After features are defined, evaluate if the default stack from `standards.md` is the right fit for THIS project. Defaults can be challenged.

Create `docs/specs/tech-stack.md` with:

- **For each default:** Keep or replace? Why?
- **Alternatives considered:** What else was evaluated?
- **Project-specific needs:** Does anything about this project require deviation?
- **Final recommendation:** Concrete stack with reasoning

Example challenges:
- Project has no UI → drop React, maybe pure API with HTMX or none
- Simple CRUD app → SQLite over Postgres
- Complex real-time features → maybe WebSocket needs affect framework choice
- Heavy background jobs → might need different patterns
- Project is tiny → maybe Elysia is overkill, Bun.serve enough

Defaults from `standards.md` stand unless there is a clear reason to deviate. Don't change for the sake of changing.

## Rules

- Document every gap before closing it
- No assumptions — collect open questions
- DB schema + invariant mapping only when spec is stable (after analysis pass)
- Every feature MUST reference at least one use case
- Derive acceptance criteria from use case postconditions + rules
- Derive test scenarios from use case scenarios
- Reference Zod schemas, don't duplicate
- If fast-check used: `bun test` must be green at the end
- Follow coding guidelines from [traedamatic/init](https://github.com/traedamatic/init)
- Follow tech stack and standards from `standards.md`
- Feature technical notes must reference the correct stack components (Elysia routes, Kysely queries, Better Auth, Tailwind, etc.)

## Review Gate

When finished, show the human:
1. Gaps found (per technique)
2. What was added (new use cases, invariants, requirements)
3. DB schema + invariant enforcement mapping
4. MVP scope: which features in, which out
5. Implementation order
6. Estimated complexity per feature (S/M/L)
7. **Tech stack proposal** — deviations from defaults with reasoning
8. Open questions and decisions
9. Question: **"Approval to start implementation?"**

STOP and wait for approval.

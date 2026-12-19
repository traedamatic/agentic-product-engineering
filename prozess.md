# Process: Agentic Product Engineering

## Overview

```
Idea → Challenge → Spec → Validate + Build → Implement
       (Dialog)    (Auto)    (Auto)            (Auto)
          ↓          ↓         ↓                 ↓
       REVIEW     REVIEW    REVIEW            REVIEW
```

4 review gates. Human approves at each before next phase starts.

Bootstrap: `/start-product` creates project with full structure.

---

## Phase 0: Challenge the Idea

**Mode:** Dialog between human and Claude
**Command:** `/challenge-idea`

**Goal:** Question the idea, expose weaknesses, sharpen the core. PRD is created only AFTER the conversation.

Claude asks questions like:
- Who exactly has this problem? How do they solve it today?
- What happens if the problem remains unsolved?
- What is the smallest possible core of the idea?
- What assumptions are baked in that could be wrong?
- Does this already exist? What do others do differently?
- What is the riskiest part of the idea?

Claude MUST:
- Ask at least 5 critical questions
- Name assumptions explicitly
- Provide counter-arguments
- Reduce the idea to its core

Claude must NOT:
- Simply agree with the idea
- Immediately write a PRD
- Suggest solutions before the problem is clear

**Result:** Sharpened idea, documented assumptions, clear problem statement → `docs/prd.md`

**REVIEW GATE:** Human confirms: "Idea is clear, proceed to spec."

---

## Phase 1: Create Spec

**Mode:** Claude works autonomously
**Command:** `/create-spec`

### 1.1 Complete PRD
- Carry over problem statement from Phase 0
- Formulate requirements
- Update `docs/prd.md`

### 1.2 Identify Actors
- People, roles, external systems
- Permission levels
- Add to `docs/prd.md`

### 1.3 Define Invariants
- Global invariant list (I1, I2, ...)
- Human-readable
- Store in `docs/invariants.md`

### 1.4 Capture Use Cases
- Overview table → `docs/usecases/overview.md`
- One file per use case → `docs/usecases/uc-[name].md`
- Each use case references relevant invariants from `docs/invariants.md`

**Result:** `docs/prd.md`, `docs/invariants.md`, `docs/usecases/`

**REVIEW GATE:** Human reviews PRD, actors, invariants, use cases.

---

## Phase 2: Validate + Build

**Mode:** Claude works autonomously (full run, no intermediate stop)
**Command:** `/validate-and-build`

### 2.1 Analysis — Find Gaps

8 techniques:

| Nr. | Technique | Key Question |
|-----|-----------|-------------|
| 1 | CRUD Check | Create, Read, Update, Delete for every entity? |
| 2 | FURPS+ | Non-functional requirements covered? |
| 3 | Lifecycle Analysis | Every actor/entity from creation to deletion? |
| 4 | Edge Cases | Extreme values, unexpected inputs? |
| 5 | Stakeholder Roles | What does each actor still need? |
| 6 | "Always Forgotten" Checklist | Login, errors, notifications, GDPR? |
| 7 | Negative Scenarios | What must NOT happen? |
| 8 | Input/Output Analysis | Inputs and outputs per use case? |

### 2.2 Complete the Spec
- New requirements from gaps → `docs/prd.md`
- Missing use cases → `docs/usecases/uc-[name].md`
- Extend invariant list → `docs/invariants.md`
- Update overview → `docs/usecases/overview.md`
- FURPS+ → `docs/furps.md`

### 2.3 DB Schema + Invariant Mapping
- Zod schemas from entities → `contracts/schemas.ts` (entity shapes, shared types)
- For each invariant: decide enforcement strategy (DB constraint vs business logic)
- Create `docs/specs/db-schema.md` — schema + invariant→enforcement mapping
- [Optional] fast-check for complex algorithms (scheduler, distribution)

### 2.4 Prioritize (MVP)

MoSCoW method:
- **Must have** — essential, non-negotiable
- **Should have** — important but not for launch
- **Could have** — nice-to-have
- **Won't have** — deliberately excluded (for now)

MVP scope → `docs/features/overview.md`

### 2.5 Define Features
- One file per feature → `docs/features/feat-[name].md`
- Each references use cases, Zod schemas, acceptance criteria
- Technical specs → `docs/specs/`

**Result:** Complete `docs/`, `contracts/schemas.ts`, `docs/specs/db-schema.md`

**REVIEW GATE:** Human reviews everything: gaps found, features, MVP scope, tech stack proposal, open questions.

---

## Phase 3: Implement

**Mode:** Claude works autonomously
**Command:** `/implement`

### 3.1 Setup Project
- Install dependencies from approved tech stack
- Docker Compose for dev environment
- DB setup with Kysely migrations (from db-schema.md + Zod schemas)
- Elysia entry point + Better Auth config
- Verify: `bun run dev` starts clean

### 3.2 Build Features (TDD, in order)

Follow implementation order from `docs/features/overview.md`. Per feature:

1. **Read** feature def + referenced use cases + invariants
2. **Write tests first** — unit from acceptance criteria, integration from use case scenarios
3. **Implement** — API routes, DB queries, business logic, UI
4. **Green** — `bun test` passes
5. **Commit** — one commit per feature, clear message

### 3.3 E2E Tests
- Playwright tests for critical user flows
- Each maps to use case main scenario

### 3.4 Final Verification
- `bun test` — all green
- `bunx playwright test` — all green
- `bun run dev` — app works
- `docker compose up` — dev env works
- Invariants hold at runtime (Zod refinements active)

**Result:** Working application, all tests green

**REVIEW GATE:** Human reviews implementation, runs app, does manual testing.

---

## Phase E: Evolve Spec (post-launch)

**Mode:** Dialog (understand change) + Autonomous (analysis + updates)
**Command:** `/evolve-spec`

**Prerequisite:** Project has completed at least Phase 2.

**Goal:** Add new use cases/features or modify existing ones while maintaining spec consistency across the full document graph.

### E.1 Understand the Change (Dialog)
- Determine mode: New UC / New Feature / Modify Existing
- Challenge the change request (like Phase 0)
- Persist the dialog in `docs/change-requests/[date]-[slug].md` (status, open questions, client answers); questions for the client are written as a ready-to-send message, status `waiting`, session may end
- Resume later with `/evolve-spec resume [slug]` and the pasted answer
- Produce Change Request Summary

### E.2 Impact Analysis (Autonomous)
- Invariant conflict analysis
- Entity schema ripple analysis
- Use case overlap analysis
- Feature dependency graph analysis
- MVP scope analysis
- Focused gap analysis (8 techniques on changed elements)
- FURPS+ impact check
- Code impact assessment (if implementation exists)

### E.3 Impact Report
- Compile findings into structured report (use `~/.local/share/agentic-workflow/templates/impact-report.md`)
- Classify impact level: LOW / MEDIUM / HIGH / BREAKING
- Archive to `docs/impact-reports/[date]-[title].md`

**REVIEW GATE 1:** Human reviews impact report, resolves conflicts, approves proceeding.

### E.4 Execute Updates (Autonomous)
- Update all affected documents in dependency order
- Add changelog entries for traceability
- Update cross-references

### E.5 Re-Validate (Autonomous)
- Full cross-reference consistency check
- Focused gap analysis on updated spec
- Run `bun test` if contracts exist

**REVIEW GATE 2:** Human reviews all changes, approves final spec.

**Result:** Updated spec with full traceability. If implementation changes needed, run `/implement`.

---

## Project Folder Structure

```
project/
├── docs/
│   ├── prd.md
│   ├── invariants.md
│   ├── furps.md
│   ├── usecases/
│   │   ├── overview.md
│   │   └── uc-*.md
│   ├── features/
│   │   ├── overview.md
│   │   └── feat-*.md
│   ├── change-requests/
│   │   └── [date]-[slug].md    # status, questions, client answers
│   ├── impact-reports/
│   │   └── [date]-[title].md
│   └── specs/
│       ├── tech-stack.md
│       └── db-schema.md        # DB schema + invariant→enforcement mapping
├── contracts/
│   └── schemas.ts              # Zod entity schemas (shared types)
├── src/
│   ├── api/
│   ├── auth/
│   ├── db/
│   ├── ui/
│   └── shared/
├── tests/
│   ├── unit/
│   ├── integration/
│   └── e2e/
├── standards.md
├── CLAUDE.md
├── docker-compose.yml
├── .env.example
├── .env                        # git ignored
└── .env.private                # git ignored
```

## Commands

| Command | Phase | Mode | Description |
|---------|-------|------|-------------|
| `/start-product` | — | Bootstrap | Create new project with full structure |
| `/challenge-idea` | 0 | Dialog | Challenge and sharpen the idea |
| `/create-spec` | 1 | Autonomous | Create PRD, actors, use cases, invariants |
| `/validate-and-build` | 2 | Autonomous | Validate spec, code contracts, features |
| `/implement` | 3 | Autonomous | Build all features (TDD) |
| `/evolve-spec` | E | Dialog + Auto | Evolve existing spec with impact analysis |

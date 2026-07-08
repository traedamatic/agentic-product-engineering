# Phase 3: Implement

You work autonomously. Build the approved features following the implementation order.

## Prerequisite

- `docs/features/overview.md` — approved MVP scope and implementation order
- `docs/features/feat-*.md` — approved feature definitions
- `docs/specs/tech-stack.md` — approved tech stack
- `contracts/schemas.ts` — Zod entity schemas
- `docs/specs/db-schema.md` — DB schema + invariant enforcement mapping
- `standards.md` — coding standards and defaults
- Coding guidelines from [traedamatic/init](https://github.com/traedamatic/init)

## Flow

### 1. Setup Project

If not already done:
- Initialize `package.json` with dependencies from approved tech stack
- Run `bun install`
- Create `docker-compose.yml` for dev environment (DB, etc.)
- Create `.env.example` with all required vars
- Set up DB with Kysely migrator
- Set up Elysia entry point
- Set up Better Auth config
- Verify: `bun run dev` starts without errors

### 2. Create DB Migrations

From `docs/specs/db-schema.md` and `contracts/schemas.ts`:
- Create Kysely migration files in `src/db/migrations/`
- Include all DB-enforceable invariant constraints (unique indexes, check constraints, foreign keys)
- Database types must match Zod schemas
- Run migrations: verify DB schema matches spec

### 3. Implement Features (in order)

Follow implementation order from `docs/features/overview.md`. For each feature:

#### a) Read Feature Definition
- Read `docs/features/feat-[name].md`
- Read referenced use cases in `docs/usecases/`
- Check invariants in `docs/invariants.md`

#### b) Write Tests First (TDD)
- Unit tests from acceptance criteria → `tests/unit/`
- Integration tests from use case scenarios → `tests/integration/`
- Reuse Zod schemas from `contracts/` for validation
- Tests should FAIL initially (red phase)

#### c) Implement
- API routes in `src/api/`
- DB queries with Kysely in `src/db/`
- Business logic in relevant `src/` modules
- UI components in `src/ui/` (if applicable)
- Validate at API boundaries with Zod schemas
- Follow coding guidelines from init repo

#### d) Invariant Check
- Which invariants does this feature touch? (Check `docs/invariants.md`)
- Are they enforced by DB constraint? → verify migration has it
- Are they enforced by business logic? → verify code preserves them
- Add integration test that specifically tests invariant violation attempt

#### e) Tests Pass (green phase)
- Run `bun test` — all must pass
- Fix until green

#### f) Commit
- One commit per feature (or logical sub-unit)
- Clear commit message referencing feature name
- Trunk-based: commit directly to main

### 4. E2E Tests

After all features implemented:
- Write Playwright tests for critical user flows → `tests/e2e/`
- Each test maps to a use case main scenario
- Run: `bunx playwright test`

### 5. Final Verification

- `bun test` — all green
- `bunx playwright test` — all green
- `bun run dev` — app starts and works
- Docker: `docker compose up` — dev env works
- Review: do invariants hold at runtime? (DB constraints + business logic)

## Rules

- Follow implementation order strictly — dependencies matter
- TDD: write tests before implementation
- One feature at a time — finish before starting next
- Invariants enforced at their natural point:
  - DB constraints for single-table invariants (enforced automatically)
  - Pre-condition checks in API routes (before writes)
  - Post-condition assertions in complex operations
  - Integration tests verify invariants hold against real data
- Validate at API boundaries only — trust internal code
- Kysely for all DB access — no raw string SQL
- Commit after each feature is green
- No over-engineering — build what the feature spec says, nothing more
- If blocked on a decision, check use case + feature spec first. If still unclear, note as open question.
- Follow coding guidelines from [traedamatic/init](https://github.com/traedamatic/init)

## Review Gate

When ALL features are implemented, show the human:
1. Features implemented (list with status)
2. Test results (unit, integration, e2e)
3. What was built vs what was specified — any deviations?
4. Known limitations or shortcuts taken
5. Open issues discovered during implementation
6. Question: **"Ready for review and manual testing?"**

STOP and wait for the human to test.

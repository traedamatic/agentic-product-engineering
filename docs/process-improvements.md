# Process Improvements — Lessons from PatchWork Project

## Problem

Phase 2 creates a `contracts/` layer (Zod schemas + invariant functions + fast-check tests) that sits in no-man's-land during implementation:

1. **Invariant functions aren't Zod refinements** — invariants are cross-entity constraints (arrays of members × assignments × weekends). Can't express as `.refine()` on a single schema.
2. **Invariant functions aren't used in app code** — business logic re-implements the same checks inline (e.g., "check 2 parents exist" in API route, not via `minimumParentsForCycle()`).
3. **fast-check tests validate the functions, not the app** — proves "this function detects violations correctly", not "our app never produces violations."
4. **Zod schemas from contracts aren't reused at runtime** — DB types (Kysely) and API validation (Elysia `t.Object()`) are separate from Zod schemas.

Result: `contracts/` is spec documentation with tests, not a production guard.

---

## Root Cause

Invariants belong in 3 places, not as a standalone testable layer:

| Where | What | How |
|-------|------|-----|
| **Docs** | Human understanding | `docs/invariants.md` — text |
| **DB** | Hard enforcement | Unique indexes, constraints, partial indexes |
| **Business logic** | Correct by construction | Code that preserves invariants, not validates after |

The `contracts/invariants.ts` layer doesn't map to any of these naturally.

---

## Proposed Changes

### Phase 2: Replace "Code Contracts" with "DB Schema Design"

**Remove:**
- `contracts/invariants.ts` — standalone invariant functions
- `contracts/invariants.test.ts` — fast-check tests for invariant functions

**Keep:**
- `contracts/schemas.ts` — Zod schemas for entities (useful as shared types, API validation)
- `docs/invariants.md` — text invariants (human communication)

**Add:**
- `docs/specs/db-schema.md` — DB schema with constraints that enforce invariants
  - Map each invariant to a DB mechanism (unique index, check constraint, foreign key, or "business logic only")
  - Identify which invariants *can't* be enforced by DB (cross-table, temporal, algorithmic) → these must be in business logic

**New step 2.3:**

```markdown
### 2.3 DB Schema + Invariant Mapping

For each invariant in `docs/invariants.md`, decide enforcement strategy:

| Invariant | DB enforceable? | Mechanism | Fallback |
|-----------|-----------------|-----------|----------|
| I1: Every weekend has caretaker | No | — | Business logic (scheduler must produce) |
| I2: No double child_free | Yes | UNIQUE INDEX on (planId, weekendDate, memberId, type) | — |
| I8: Exactly one admin | Yes | Partial UNIQUE INDEX on (familyId) WHERE isAdmin=1 | — |
| I10: User max 1 family | Yes | Partial UNIQUE INDEX on (userId) WHERE status='active' | — |
| I12: No overlapping cycles | No (range overlap) | — | Business logic (check before insert) |

Create `docs/specs/db-schema.md` documenting this mapping.
Create Kysely migration with all DB-enforceable constraints.
```

### Phase 3: Wire invariants into business logic explicitly

**Change implementation rule from:**
> "Reuse Zod schemas from contracts/ — do NOT duplicate validation logic"

**To:**
> "Invariants are enforced at their natural point:
> - DB constraints for single-table invariants (enforced automatically)
> - Pre-condition checks in API routes (before writes)
> - Post-condition assertions in complex operations (scheduler output)
> - Integration tests verify invariants hold against real data"

**Add to feature implementation checklist:**

```markdown
#### b.5) Invariant check
- Which invariants does this feature touch?
- Are they enforced by DB constraint? → verify migration has it
- Are they enforced by business logic? → verify code preserves them
- Add integration test that specifically tests invariant violation attempt
```

### Zod Schemas: Clarify role

**Current claim:** "Zod schemas reused at runtime"
**Reality:** Elysia uses its own `t.Object()` validation. Kysely has its own types. Zod schemas sit unused.

**Options (pick one per project in tech stack decision):**

1. **Zod as source of truth** — derive Elysia validation + Kysely types from Zod. Requires adapter code.
2. **Zod as spec artifact only** — keep in `contracts/` as documentation, accept that runtime validation is framework-native.
3. **Drop Zod schemas** — use Elysia `t.Object()` for API validation, Kysely types for DB. Invariants as text in docs + DB constraints + business logic.

Recommend option 2 for most projects. Option 1 only if project has many shared types between API/DB/frontend.

### fast-check: Narrow scope

**Current:** Tests invariant stub functions with random data.
**Better:** Use fast-check only where it adds real value:

- **Algorithm testing** — scheduler fairness, distribution algorithms. Generate random inputs, verify output properties.
- **Serialization roundtrips** — parse → serialize → parse = same result.
- **Edge case discovery** — date math, timezone handling, numeric overflow.

Don't use fast-check to test simple boolean functions. Unit tests are clearer.

---

## Updated Process Flow

```
Phase 0: Challenge idea        → REVIEW GATE
Phase 1: Create spec           → REVIEW GATE
  - PRD, actors, use cases
  - Invariants as text (docs/invariants.md)
Phase 2: Validate + features   → REVIEW GATE
  - Gap analysis (8 techniques)
  - Zod schemas (contracts/schemas.ts) — entity shapes
  - DB schema with invariant mapping (docs/specs/db-schema.md)
  - Feature definitions + prioritization
  - Tech stack decision
  - [Optional] fast-check for complex algorithms
Phase 3: Implement             → REVIEW GATE
  - DB migrations WITH constraints
  - Business logic preserves invariants by construction
  - Integration tests verify invariant violations are rejected
  - E2E tests for user flows
```

---

## Updated Folder Structure

```
project/
├── docs/
│   ├── prd.md
│   ├── invariants.md           # Text invariants (human-readable)
│   ├── furps.md
│   ├── usecases/
│   ├── features/
│   └── specs/
│       ├── tech-stack.md
│       └── db-schema.md        # NEW: schema + invariant→enforcement mapping
├── contracts/
│   └── schemas.ts              # Zod entity schemas (shared types)
├── src/                        # Invariants enforced HERE, not in contracts/
├── tests/
```

Removed: `contracts/invariants.ts`, `contracts/invariants.test.ts`

---

## Files to Update

| File | Change |
|------|--------|
| `prozess.md` | Replace §2.3 "Code Contracts" with "DB Schema + Invariant Mapping" |
| `commands/validate-and-build.md` | Update step 3, remove invariants.ts/test, add db-schema.md |
| `commands/implement.md` | Add invariant enforcement checklist per feature |
| `standards.md` | Clarify Zod role, narrow fast-check scope |
| `CLAUDE.md` | Update folder structure, remove contracts/invariants references |
| `templates/invariants.md` | Add enforcement column to invariant template |

---

## Summary

| Before | After |
|--------|-------|
| Invariants as standalone TS functions | Invariants in docs + DB + business logic |
| fast-check tests invariant stubs | fast-check tests algorithms |
| Zod "reused at runtime" (not really) | Zod as spec artifact, framework-native validation |
| `contracts/invariants.ts` (no-man's-land) | Enforcement at natural points |
| Implicit "hope business logic is correct" | Explicit invariant→enforcement mapping |

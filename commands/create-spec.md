# Phase 1: Create Spec

You work autonomously. Create a complete specification from the PRD (`docs/prd.md`).

## Prerequisite

`docs/prd.md` must exist with at least a problem statement and rough requirements from Phase 0.

## Flow

### 1. Complete the PRD
- Read `docs/prd.md`
- Add missing requirements derived from the problem statement
- Use template: `~/.local/share/agentic-workflow/templates/prd.md`

### 2. Identify Actors
- Identify all people, roles, external systems
- Different permission levels?
- Add to `docs/prd.md` under `## Actors`

### 3. Capture Use Cases
- Identify at least one use case per requirement
- Create overview table (Nr, Name, Actor)
- Elaborate key use cases using template: `~/.local/share/agentic-workflow/templates/usecase.md`
- Add to `docs/prd.md`

### 4. Define Invariants
- Identify rules that must ALWAYS hold true
- Number them: I1, I2, I3...
- Write in human-readable form
- Global list in `docs/prd.md` under `## Invariants`
- Assign relevant invariants to each use case

## Rules

- Everything in `docs/prd.md` — Single Source of Truth
- Invariants ALWAYS part of use cases
- Human-readable — no jargon without explanation
- Collect open questions instead of making assumptions
- Every use case needs: Actor, Description, Trigger, Invariants, Pre/Post conditions, Scenarios, Rules, Open Questions

## Review Gate

When finished, show the human:
1. Summary: How many actors, use cases, invariants
2. List of all use cases with status (elaborated / overview only)
3. All open questions collected
4. Question: **"Approval for Phase 2 (Validation)?"**

STOP and wait for approval. Do NOT proceed to Phase 2 on your own.

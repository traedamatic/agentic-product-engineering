# Implementation Standards

## Coding Guidelines

Follow guidelines from [github.com/traedamatic/init](https://github.com/traedamatic/init).

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Runtime** | Bun |
| **Language** | TypeScript |
| **API** | Elysia |
| **UI** | React (or HTMX for simpler apps) |
| **UI Components** | shadcn/ui for React, DaisyUI for HTMX |
| **Styling** | Tailwind CSS |
| **Auth** | Better Auth |
| **Database** | SQLite or Postgres (per project) |
| **Query Builder** | Kysely (type-safe SQL, no ORM) |
| **Contracts** | Zod (entity shapes, shared types) |
| **Dev Environment** | Docker |

## Testing

| Type | Tool |
|------|------|
| **Unit / Integration** | bun test |
| **Property-Based** | fast-check (algorithms, serialization, edge cases only) |
| **E2E** | Playwright |
Zod schemas in `contracts/schemas.ts` define entity shapes as shared types. Per project, decide Zod's runtime role:
- **Option 1: Zod as source of truth** — derive Elysia validation + Kysely types from Zod. Requires adapters.
- **Option 2: Zod as spec artifact** (recommended) — keep as documentation and shared types, use framework-native validation at runtime.
- **Option 3: Drop Zod** — use Elysia `t.Object()` for API, Kysely types for DB.

fast-check only where it adds real value: algorithm testing (scheduler, distribution), serialization roundtrips, edge case discovery (dates, timezone, overflow). Not for simple boolean checks — unit tests are clearer.

## Git Workflow

- **Trunk-based development** — commit directly to main
- Claude is the sole coder
- No feature branches, no PRs
- Commit often, small commits, clear messages

## Repo Structure

Monorepo. Everything in one repo.

```
project/
├── docs/                  # Spec artifacts
├── contracts/             # Zod entity schemas (shared types)
├── src/
│   ├── api/               # Elysia routes
│   ├── auth/              # Better Auth config
│   ├── db/                # Kysely setup, migrations
│   ├── ui/                # React components (or HTMX templates)
│   └── shared/            # Shared types, utils
├── tests/
│   ├── unit/
│   ├── integration/
│   └── e2e/               # Playwright
├── docker-compose.yml
├── Dockerfile
├── .env.example           # Template, committed
├── .env                   # Local overrides, git ignored
├── .env.private           # Secrets, git ignored
├── .gitignore
├── bunfig.toml
├── package.json
├── tsconfig.json
└── CLAUDE.md
```

## Environment

- `.env.example` — committed, documents all vars with placeholder values
- `.env` — local config, git ignored
- `.env.private` — secrets (API keys, DB passwords), git ignored
- Docker Compose loads both `.env` and `.env.private`

## Database

- **Kysely** for all queries — type-safe, close to raw SQL
- Migrations via Kysely migrator
- No ORM magic, explicit queries
- Zod schemas define entity shapes; Kysely types match DB schema
- Invariants enforced at natural points: DB constraints + business logic (see `docs/specs/db-schema.md`)

## UI Components

- **React projects → shadcn/ui**
  - Copy-paste components, not a dependency — code lives in your repo
  - Built on Radix primitives (accessible out of box)
  - Tailwind-native styling
  - Full control, no version lock-in
- **HTMX projects → DaisyUI**
  - Tailwind plugin, class-based only
  - No JavaScript needed
  - Simple, fast

## Auth

- **Better Auth** with Elysia plugin
- Session-based by default
- Configure per project (email/password, OAuth, etc.)

## Deployment

Decided per project, later. Docker-ready from start.

## CI/CD

None for now. Manual deployment.

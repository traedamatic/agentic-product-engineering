# Bootstrap: Start New Product

Initialize a new project with the Agentic Product Engineering process.

## Prerequisite

Run `install.sh` from the agentic-product-engineering repo once. It installs the commands into `~/.claude/commands/` and the templates and project files into `~/.local/share/agentic-workflow/`. If `~/.local/share/agentic-workflow/project/CLAUDE.md` does not exist, tell the user to run `install.sh` and stop.

## What You Need

The user provides a project name. If not given, ask for it.

## Flow

### 1. Create Project Structure

Create the following folder structure in the current working directory (or specified path). If `<project-name>/` already exists and is not empty, stop and ask — never overwrite existing files.

```
<project-name>/
├── docs/
│   ├── usecases/
│   ├── features/
│   ├── change-requests/
│   ├── impact-reports/
│   └── specs/
├── contracts/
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
```

### 2. Copy Project-Level Files

Copy from `~/.local/share/agentic-workflow/project/`:
- `CLAUDE.md` → `<project-name>/CLAUDE.md`, then replace `<project-name>` in its heading and fill in
  the one-line product description if the user gave one
- `standards.md` → `<project-name>/standards.md`
- `dev-workflow.md` → `<project-name>/dev-workflow.md` (TDD + code review + security review)

The copied `CLAUDE.md` already contains `Project type: dev`, `` Test command: `bun test` `` and the
`@dev-workflow.md` import, which the project-check hook expects. Keep those lines. The project keeps
its own copy of the workflow so it travels with the repo; `/update-workflow` does not change it.

### 3. Create Initial Files

**`.gitignore`:**
```
node_modules/
.env
.env.private
dist/
.DS_Store
```

**`.env.example`:**
```
# Database
DATABASE_URL=sqlite://./dev.db

# App
PORT=3000
NODE_ENV=development
```

**`package.json`:**
```json
{
  "name": "<project-name>",
  "version": "0.0.1",
  "private": true,
  "scripts": {
    "dev": "bun run src/index.ts",
    "test": "bun test",
    "test:e2e": "bunx playwright test"
  }
}
```

**`tsconfig.json`:**
```json
{
  "compilerOptions": {
    "target": "ESNext",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "outDir": "./dist",
    "rootDir": ".",
    "types": ["bun-types"]
  },
  "include": ["src", "contracts", "tests"]
}
```

### 4. Initialize Git

Put a `.gitkeep` into every empty folder from step 1 so git keeps them. Then:

```bash
cd <project-name>
git init -b main
mkdir -p git_hooks
printf '#!/bin/sh\n# Block commits with failing tests\nbun test --pass-with-no-tests\n' > git_hooks/pre-commit
chmod +x git_hooks/pre-commit
git config core.hooksPath git_hooks
git add .
git commit -m "Initial project setup with Agentic Product Engineering process"
```

(`--pass-with-no-tests` lets the first commits through before any test exists.)

### 5. Show Next Steps

After setup, tell the user:

```
Project <project-name> created.

Structure:
  docs/          -> specs, use cases, features
  contracts/     -> Zod entity schemas
  src/           -> application code
  tests/         -> unit, integration, e2e
  standards.md   -> tech stack defaults

Every code change follows dev-workflow.md: TDD (red → green → refactor),
/code-review, /security-review, then commit. A pre-commit hook runs the tests.

Commands (global, always up-to-date):
  /challenge-idea      -> Phase 0: Discuss & challenge your idea
  /create-spec         -> Phase 1: Create spec autonomously
  /validate-and-build  -> Phase 2: Validate + define features
  /implement           -> Phase 3: Build it
  /evolve-spec         -> Phase E: Add/modify use cases & features

Templates at ~/.local/share/agentic-workflow/templates/ (used by commands automatically).

Product with a UI? Run /impeccable init to create DESIGN.md, the design system
every user-facing feature will follow.

Next: Run /challenge-idea to start with your idea.
```

# Bootstrap: Start New Product

Initialize a new project with the Agentic Product Engineering process.

## Prerequisite

Run `install.sh` from the agentic-product-engineering repo first. This installs commands and templates globally under `~/.claude/`.

## What You Need

The user provides a project name. If not given, ask for it.

## Flow

### 1. Create Project Structure

Create the following folder structure in the current working directory (or specified path):

```
<project-name>/
├── docs/
│   ├── usecases/
│   ├── features/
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

Copy from `~/konekto/Projects/agentic-product-engineering/`:
- `CLAUDE.md` → `<project-name>/CLAUDE.md`
- `standards.md` → `<project-name>/standards.md`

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

```bash
cd <project-name>
git init
git add .
git commit -m "Initial project setup with Agentic Product Engineering process"
```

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

Commands (global, always up-to-date):
  /user:challenge-idea      -> Phase 0: Discuss & challenge your idea
  /user:create-spec         -> Phase 1: Create spec autonomously
  /user:validate-and-build  -> Phase 2: Validate + define features
  /user:implement           -> Phase 3: Build it
  /user:evolve-spec         -> Phase E: Add/modify use cases & features

Templates at ~/.claude/templates/ (used by commands automatically).

Next: Run /user:challenge-idea to start with your idea.
```

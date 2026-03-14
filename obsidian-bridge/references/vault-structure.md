# Vault Structure — CodeDocs

## Canonical Directory Tree

```
CodeDocs/
├── Projects/
│   ├── {ProjectName}/
│   │   ├── tasks.md              # Tasks in emoji format
│   │   ├── dashboard.md          # Tasks + Dataview queries
│   │   ├── glossary.md           # Project-specific terminology
│   │   ├── decisions/
│   │   │   └── NNN-slug.md       # Architecture Decision Records
│   │   ├── research/
│   │   │   └── slug.md           # Research notes
│   │   └── sessions/
│   │       └── YYYY-MM-DD-slug.md  # Session handoff notes
│   └── _dashboard.md             # Master dashboard — all projects overview
│
├── Knowledge/
│   ├── Learnings/
│   │   ├── {Language}/
│   │   │   ├── {Framework}/
│   │   │   │   └── YYYY-MM-DD-slug.md
│   │   │   └── General/
│   │   │       └── YYYY-MM-DD-slug.md
│   │   └── _index.md             # MOC — Dataview TABLE grouped by language
│   │
│   ├── Patterns/
│   │   ├── {Language}/
│   │   │   ├── {Framework}/
│   │   │   │   └── slug.md
│   │   │   └── General/
│   │   └── _index.md
│   │
│   └── Environment/
│       ├── {Stack}/
│       │   └── slug.md
│       └── _index.md
│
├── Glossary/                     # Shared domain terms across projects
│   └── {domain}.md               # e.g., ecommerce.md, shipping.md
│
├── General/
│   └── tasks.md                  # Tasks not tied to any project
│
└── Templates/                    # Obsidian template files
    ├── learning.md
    ├── task-list.md
    ├── decision.md
    ├── research.md
    ├── environment.md
    ├── session-handoff.md
    ├── pattern.md
    └── glossary-entry.md
```

## Naming Conventions

| Artifact | Path Pattern | Example |
|---|---|---|
| Project tasks | `Projects/{name}/tasks.md` | `Projects/ShipFast/tasks.md` |
| Project dashboard | `Projects/{name}/dashboard.md` | `Projects/ShipFast/dashboard.md` |
| Project glossary | `Projects/{name}/glossary.md` | `Projects/ShipFast/glossary.md` |
| ADR | `Projects/{name}/decisions/NNN-slug.md` | `Projects/ShipFast/decisions/001-postgres-over-sqlite.md` |
| Research | `Projects/{name}/research/slug.md` | `Projects/ShipFast/research/bring-api-booking-flow.md` |
| Session | `Projects/{name}/sessions/YYYY-MM-DD-slug.md` | `Projects/ShipFast/sessions/2026-03-13-shipping-label-api.md` |
| Learning | `Knowledge/Learnings/{Lang}/{Framework}/YYYY-MM-DD-slug.md` | `Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-gotcha.md` |
| Pattern | `Knowledge/Patterns/{Lang}/{Framework}/slug.md` | `Knowledge/Patterns/TypeScript/Next.js/api-client-with-retry.md` |
| Environment | `Knowledge/Environment/{Stack}/slug.md` | `Knowledge/Environment/Laravel/servbay-php82-requirement.md` |
| Shared glossary | `Glossary/{domain}.md` | `Glossary/ecommerce.md` |

## Project Detection

The project name is derived from the current working directory:
1. Read `package.json` → `name` field
2. Read `composer.json` → `name` field (use last segment after `/`)
3. Read `Cargo.toml` → `[package] name`
4. Read `go.mod` → module path (last segment)
5. Read `pyproject.toml` → `[project] name`
6. Fall back to directory name
7. Convert to PascalCase for vault folder name

## Stack Detection

Detect language/framework from project manifests for Knowledge/ searches:
- `package.json` with `next` → TypeScript/Next.js
- `package.json` with `react` → TypeScript/React (or JavaScript/React)
- `composer.json` with `laravel/framework` → PHP/Laravel
- `Cargo.toml` → Rust/General
- `go.mod` → Go/General
- `pyproject.toml` with `django` → Python/Django
- `pyproject.toml` with `fastapi` → Python/FastAPI

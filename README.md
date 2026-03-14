# Obsidian Bridge

A Claude Code skill that provides persistent knowledge management across coding sessions using the [Obsidian CLI](https://github.com/anthropics/obsidian-cli) and a `CodeDocs` vault.

Auto-captures learnings, decisions, research, tasks, patterns, environment gotchas, glossary terms, and session handoffs — then surfaces that knowledge in future sessions so you never debug the same issue twice.

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed and working
- [Obsidian](https://obsidian.md/) installed with a vault named `CodeDocs`
- [Obsidian CLI](https://github.com/anthropics/obsidian-cli) installed and accessible as `obsidian` in your PATH
- Obsidian plugins: [Tasks](https://publish.obsidian.md/tasks/) and [Dataview](https://blacksmithgu.github.io/obsidian-dataview/)

Verify the CLI is working:

```bash
obsidian vault=CodeDocs folders
```

## Installation

```bash
git clone <repo-url> obsidian-bridge
cd obsidian-bridge
./install.sh
```

The install script symlinks the skill into `~/.claude/skills/obsidian-bridge`. Restart Claude Code after installing.

### Initialize the Vault

Run this once to bootstrap the `CodeDocs` vault directory structure:

```bash
./obsidian-bridge/scripts/vault-init.sh
```

This creates:

```
CodeDocs/
├── Projects/
│   └── _dashboard.md          # Master dashboard with cross-project queries
├── Knowledge/
│   ├── Learnings/_index.md    # MOC with Dataview TABLE
│   ├── Patterns/_index.md
│   └── Environment/_index.md
├── Glossary/
└── General/
    └── tasks.md               # Non-project tasks
```

You can also initialize from within Claude Code using `/obs init`.

## Usage

The skill is invoked as `/obs` and works in two modes: **auto-trigger** (the skill fires automatically based on what's happening in your session) and **slash commands** (you invoke explicitly).

### Slash Commands

| Command | Purpose |
|---|---|
| `/obs do-something` | Prepare a milestone brief from your top-priority tasks, sorted by priority and due date. Output is formatted for `/gsd:new-milestone`. |
| `/obs status` | Quick project dashboard — task counts by priority, overdue tasks, latest session handoff, recent decisions, knowledge base counts. |
| `/obs review` | Audit the vault for overdue tasks, stale proposed decisions (>4 weeks), old environment notes (>6 months), and consolidation opportunities. |
| `/obs init` | Run the vault initialization script. |

### Auto-Trigger Skills

These fire automatically when Claude detects the right conditions during your session. You don't need to invoke them — they activate based on context.

| Skill | Triggers When | What It Creates |
|---|---|---|
| **Tasks** | Out-of-scope work identified, user defers something ("let's do that later"), TODO comment spotted, explicit request | Task entry in `Projects/{name}/tasks.md` using Obsidian Tasks emoji format with Dataview inline fields |
| **Learnings** | >15 min debugging, surprising framework behavior, "gotcha" moments, obscure solutions | Note in `Knowledge/Learnings/{Language}/{Framework}/` |
| **Decisions** | Architectural choice made, "decided to use X", "going with Y over Z" | ADR in `Projects/{name}/decisions/NNN-slug.md` |
| **Research** | Substantial web search, API investigation, documentation deep-dive | Note in `Projects/{name}/research/slug.md` |
| **Environment** | Dependency conflict, version pinning, platform-specific behavior, setup gotcha | Note in `Knowledge/Environment/{Stack}/slug.md` |
| **Session Handoff** | "Wrap up", "let's stop", session ending, stopping point | Note in `Projects/{name}/sessions/YYYY-MM-DD-slug.md` with completed tasks marked done |
| **Patterns** | Clean reusable code pattern discovered, "good pattern", "worth saving" | Note in `Knowledge/Patterns/{Language}/{Framework}/slug.md` |
| **Glossary** | Domain terminology encountered, abbreviations, project conventions | Entry in `Projects/{name}/glossary.md` or `Glossary/{domain}.md` |

### Project Detection

The skill automatically detects your current project from the working directory by reading project manifests:

| File | Detection |
|---|---|
| `package.json` | `name` field |
| `composer.json` | `name` field (last segment after `/`) |
| `Cargo.toml` | `[package] name` |
| `go.mod` | Module path (last segment) |
| `pyproject.toml` | `[project] name` |
| *(none found)* | Falls back to directory name |

The project name is converted to PascalCase for the vault folder (e.g., `ship-fast` becomes `Projects/ShipFast/`).

If the project folder doesn't exist in the vault yet, it's scaffolded automatically with `tasks.md`, `dashboard.md`, and `glossary.md`.

### Stack Detection

The language/framework stack is detected from your project manifest to target Knowledge/ searches:

- `package.json` + `next` → TypeScript/Next.js
- `composer.json` + `laravel/framework` → PHP/Laravel
- `Cargo.toml` → Rust/General
- `go.mod` → Go/General
- `pyproject.toml` + `django` → Python/Django

This determines which Knowledge/ subdirectories are searched when loading context.

## Vault Structure

```
CodeDocs/
├── Projects/
│   ├── {ProjectName}/
│   │   ├── tasks.md                          # Task backlog (emoji format)
│   │   ├── dashboard.md                      # Tasks + Dataview queries
│   │   ├── glossary.md                       # Project-specific terminology
│   │   ├── decisions/NNN-slug.md             # Architecture Decision Records
│   │   ├── research/slug.md                  # Research notes
│   │   └── sessions/YYYY-MM-DD-slug.md       # Session handoff notes
│   └── _dashboard.md                         # Master dashboard
│
├── Knowledge/
│   ├── Learnings/{Language}/{Framework}/      # Code learnings & debugging insights
│   ├── Patterns/{Language}/{Framework}/       # Reusable code patterns
│   └── Environment/{Stack}/                  # Environment & dependency gotchas
│
├── Glossary/{domain}.md                      # Shared domain terms
│
├── General/tasks.md                          # Non-project tasks
│
└── Templates/                                # Obsidian templates
```

**Project-scoped** artifacts (tasks, decisions, research, sessions, glossary) live under `Projects/{name}/`. **Reusable knowledge** (learnings, patterns, environment notes) lives under `Knowledge/`, organized by language and framework, so it's accessible across all projects.

## Task Format

Tasks use the [Obsidian Tasks](https://publish.obsidian.md/tasks/) emoji format combined with [Dataview](https://blacksmithgu.github.io/obsidian-dataview/) inline fields:

```markdown
- [ ] #task SF-012 Fix timezone handling in shipping label generation [project:: ShipFast] [category:: bug] [severity:: critical] 🔺 ➕ 2026-03-13 📅 2026-05-08
  - **Context:** Bring API returns timestamps in UTC but we format with local timezone.
  - **Refs:** [[Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-gotcha]]
```

### Priority Mapping

| Priority | Emoji | Severity |
|---|---|---|
| Highest | `🔺` | critical |
| High | `⏫` | high |
| Medium | `🔼` | medium |
| Low | `🔽` | low |

### Categories

`bug` | `tech-debt` | `feature` | `refactor` | `performance` | `security` | `docs`

## Context Loading Strategy

The skill uses a three-tier strategy to avoid flooding the context window:

| Tier | What | Cost | When |
|---|---|---|---|
| **Tier 1** | Counts only (`search ... total`) | ~0 tokens | Always — "Found 8 learnings for Next.js" |
| **Tier 2** | Titles + frontmatter (`search ... format=json`) | ~50-100 tokens/note | When deciding which notes are relevant |
| **Tier 3** | Full note read | ~200-500 tokens/note | Only when directly relevant to current task, max 2-3 notes |

Knowledge is loaded **lazily** — not at session start, but at the moment it becomes relevant (e.g., about to write a server action → check for server action learnings).

## GSD Integration

Obsidian Bridge and [GSD](https://github.com/gsd) are complementary but decoupled. No bidirectional sync, no file parsing between systems.

**Obsidian → GSD:** `/obs do-something` prepares a milestone brief from Obsidian tasks. You paste the output into `/gsd:new-milestone`.

**GSD → Obsidian:** At session end, the session-handoff skill fires naturally. It marks completed Obsidian tasks as done and creates a handoff note based on what happened during the session — no GSD file parsing involved.

## Architecture

```
obsidian-bridge/
├── SKILL.md                   # Router — intent detection, project/stack detection,
│                              #   context loading, scaffolding (~260 lines)
├── skills/                    # Auto-trigger sub-skills
│   ├── tasks.md               #   Task management
│   ├── learnings.md           #   Code learnings & debugging insights
│   ├── decisions.md           #   Architecture Decision Records
│   ├── research.md            #   Research notes
│   ├── environment.md         #   Environment & dependency gotchas
│   ├── session-handoff.md     #   Session handoff notes
│   ├── patterns.md            #   Reusable code patterns
│   └── glossary.md            #   Project & shared glossary
├── commands/                  # Slash command handlers
│   ├── do-something.md        #   /obs do-something
│   ├── status.md              #   /obs status
│   └── review.md              #   /obs review
├── references/                # Loaded on demand by sub-skills
│   ├── obsidian-cli.md        #   CLI command reference
│   ├── vault-structure.md     #   Canonical directory tree
│   ├── frontmatter-schemas.md #   YAML frontmatter schemas
│   ├── tasks-format.md        #   Tasks emoji format + Dataview fields
│   └── linking-conventions.md #   Wikilink & tag standards
├── templates/                 # Source-of-truth for vault templates
│   ├── learning.md
│   ├── task-list.md
│   ├── decision.md
│   ├── research.md
│   ├── environment.md
│   ├── session-handoff.md
│   ├── pattern.md
│   ├── glossary-entry.md
│   └── dashboards/
│       ├── project-dashboard.md
│       └── master-dashboard.md
└── scripts/
    └── vault-init.sh          # Bootstraps vault directories
```

### How Routing Works

```
/obs do-something  →  Read commands/do-something.md, follow it
/obs status        →  Read commands/status.md, follow it
/obs review        →  Read commands/review.md, follow it
/obs init          →  Run scripts/vault-init.sh

(auto-triggered)   →  Match intent via keyword table → Read skills/{matched}.md, follow it
```

All vault operations go through the `obsidian` CLI — the skill never reads or writes vault files directly via the filesystem. The `allowed-tools` restriction enforces this: `Bash(obsidian:*)`.

## Customization

### Different Vault Name

The vault name `CodeDocs` is referenced throughout the skill files. To use a different vault, search and replace `CodeDocs` across all files in the `obsidian-bridge/` directory.

### Vault Initialization with a Different Vault

```bash
./obsidian-bridge/scripts/vault-init.sh MyVaultName
```

## Troubleshooting

**Skill not appearing after install:**
Restart Claude Code. Skills are loaded at startup.

**`obsidian` command not found:**
Ensure the Obsidian CLI is installed and in your PATH. Test with `obsidian --help`.

**Vault not found:**
Ensure you have a vault named `CodeDocs` (or your custom name) registered in Obsidian. Check with `obsidian vaults`.

**Tasks/Dataview queries not rendering:**
Install the [Tasks](https://publish.obsidian.md/tasks/) and [Dataview](https://blacksmithgu.github.io/obsidian-dataview/) community plugins in Obsidian.

## License

MIT

# Obsidian Plugin for Claude Code — Plan

## Plugin Identity

**Name:** `obsidian-bridge`
**Purpose:** Persistent knowledge management, task tracking, and research storage for Claude Code sessions, using Obsidian as the backend via the `obsidian` CLI.
**Default vault:** `CodeDocs` (configurable per-skill via user override)

---

## Architecture Overview

```
obsidian-bridge/
├── SKILL.md                        # Router skill — reads request, delegates to the right sub-skill
├── skills/
│   ├── learnings.md                # Skill 1: Code learnings & mistakes
│   ├── tasks.md                    # Skill 2: Task management (Obsidian Tasks plugin format)
│   ├── research.md                 # Skill 3: Research notes
│   ├── decisions.md                # Skill 4: Architecture Decision Records
│   ├── environment.md              # Skill 5: Environment & dependency gotchas
│   ├── session-handoff.md          # Skill 6: Session handoff notes
│   ├── patterns.md                 # Skill 7: Code patterns & snippets
│   └── glossary.md                 # Skill 8: Project glossary & conventions
├── commands/
│   ├── do-something.md             # /obs:do-something — milestone from top tasks
│   ├── status.md                   # /obs:status — project dashboard
│   └── review.md                   # /obs:review — stale content audit
├── references/
│   ├── vault-structure.md          # Canonical directory tree & naming conventions
│   ├── linking-conventions.md      # Obsidian wikilink & tag standards
│   ├── frontmatter-schemas.md      # YAML frontmatter schemas for each note type
│   ├── tasks-format.md             # Obsidian Tasks emoji format + Dataview query reference
│   └── obsidian-cli.md             # CLI command reference — the commands skills actually use
├── templates/                      # Obsidian template files, copied into vault on init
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
    └── vault-init.sh               # Bootstraps vault directories, templates & dashboards
```

### Key Design Decisions

1. **Single SKILL.md as router.** The root SKILL.md stays under 500 lines. It identifies which sub-skill to load based on the trigger, then reads the relevant file from `skills/`. This keeps context lean.

2. **Obsidian CLI for all vault operations.** The CLI has full CRUD (`create`, `read`, `append`, `prepend`, `move`, `delete`), native task management (`tasks`, `task`), frontmatter manipulation (`property:set`, `property:read`), search (`search`, `search:context`), and template support (`template:read`, `create template=<name>`). No direct file system access needed.

3. **Hybrid vault structure: Projects + Knowledge.** Project-scoped artifacts (tasks, decisions, research, sessions, glossary) live under `Projects/{name}/`. Reusable knowledge (learnings, patterns, environment notes) lives under `Knowledge/`, organized by language/framework. Optimized for file tree / sidebar browsing.

4. **Dual metadata strategy: frontmatter + Tasks emoji format.** Page-level metadata lives in YAML frontmatter (manipulated via `property:set`). Task-level metadata uses the Obsidian Tasks emoji format (📅 due, ⏳ scheduled, 🔺 priority, etc.). Additional structured context uses Dataview inline fields `[key:: value]`.

5. **Two plugin dependencies assumed.** The vault requires the **Tasks** plugin and **Dataview**. Templates include both `tasks` and `dataview` code blocks.

---

## Obsidian CLI — Command Reference for Skills

All commands target the `CodeDocs` vault by default: `obsidian <command> vault=CodeDocs [options]`

### File Operations

| Operation | Command | Notes |
|---|---|---|
| Create a file | `obsidian create vault=CodeDocs path="Projects/ShipFast/tasks.md" content="..."` | Supports `template=<name>`, `overwrite` |
| Create from template | `obsidian create vault=CodeDocs path="Projects/ShipFast/dashboard.md" template="project-dashboard"` | Uses vault's Templates/ folder |
| Read a file | `obsidian read vault=CodeDocs path="Projects/ShipFast/tasks.md"` | Returns full file contents |
| Append to file | `obsidian append vault=CodeDocs path="Projects/ShipFast/tasks.md" content="..."` | Use for adding tasks |
| Prepend to file | `obsidian prepend vault=CodeDocs path="Projects/ShipFast/tasks.md" content="..."` | Use for adding to top of file |
| Delete a file | `obsidian delete vault=CodeDocs path="..." permanent` | `permanent` skips trash |
| Move/rename | `obsidian move vault=CodeDocs path="..." to="..."` | Obsidian updates wikilinks automatically |

### Task Operations (Native)

| Operation | Command | Notes |
|---|---|---|
| List all open tasks | `obsidian tasks vault=CodeDocs todo format=json` | Returns all incomplete tasks vault-wide |
| List tasks in project | `obsidian tasks vault=CodeDocs path="Projects/ShipFast" todo format=json` | Scoped to project folder |
| List done tasks | `obsidian tasks vault=CodeDocs done format=json` | Completed tasks |
| List tasks verbose | `obsidian tasks vault=CodeDocs todo verbose` | Groups by file with line numbers |
| Toggle a task | `obsidian task vault=CodeDocs path="Projects/ShipFast/tasks.md" line=5 toggle` | Toggles checkbox |
| Mark task done | `obsidian task vault=CodeDocs path="Projects/ShipFast/tasks.md" line=5 done` | Sets `[x]` |
| Count tasks | `obsidian tasks vault=CodeDocs todo total` | Returns count only |

**Key insight:** The `tasks` command with `format=json` gives us structured task data including file path and line numbers. The `task` command with `line=<n>` lets us toggle specific tasks. This means `/obs:do-something` can read tasks, sort them, and mark them done — all through the CLI.

### Frontmatter / Property Operations

| Operation | Command | Notes |
|---|---|---|
| Set a property | `obsidian property:set vault=CodeDocs path="..." name="status" value="accepted" type=text` | Supports text, list, number, checkbox, date, datetime |
| Read a property | `obsidian property:read vault=CodeDocs path="..." name="status"` | Returns the value |
| Remove a property | `obsidian property:remove vault=CodeDocs path="..." name="status"` | Removes from frontmatter |
| List properties | `obsidian properties vault=CodeDocs path="..." format=yaml` | Shows all properties on a file |

**Key insight:** We can manage frontmatter without parsing YAML. When creating a decision and later superseding it, we just `property:set name="status" value="superseded"` on the old file.

### Search Operations

| Operation | Command | Notes |
|---|---|---|
| Search vault | `obsidian search vault=CodeDocs query="..." format=json` | Text search across vault |
| Search in folder | `obsidian search vault=CodeDocs query="..." path="Projects/ShipFast" format=json` | Scoped to folder |
| Search with context | `obsidian search:context vault=CodeDocs query="..." format=json` | Returns matching lines |
| Count matches | `obsidian search vault=CodeDocs query="..." total` | Returns count only |

**Useful for `/obs:review`:** Search for `📅 2026-0[1-2]` to find tasks with old due dates. Search for `status: proposed` to find stale decisions.

### Folder & File Listing

| Operation | Command | Notes |
|---|---|---|
| List folders | `obsidian folders vault=CodeDocs folder="Projects"` | Lists project folders |
| Check folder exists | `obsidian folder vault=CodeDocs path="Projects/ShipFast"` | Returns folder info |
| List files in folder | `obsidian files vault=CodeDocs folder="Projects/ShipFast"` | Lists all files |
| Count files | `obsidian files vault=CodeDocs folder="Projects/ShipFast" total` | Returns count only |

### Tag Operations

| Operation | Command | Notes |
|---|---|---|
| List all tags | `obsidian tags vault=CodeDocs counts sort=count` | Vault-wide tag overview |
| Tag info | `obsidian tag vault=CodeDocs name="#task" verbose` | Shows files using the tag |
| Tags on a file | `obsidian tags vault=CodeDocs path="..." format=json` | Tags for specific file |

### Template Operations

| Operation | Command | Notes |
|---|---|---|
| List templates | `obsidian templates vault=CodeDocs` | Available templates |
| Read a template | `obsidian template:read vault=CodeDocs name="learning" resolve title="..."` | Resolves variables like `{{date}}` |

### Backlinks

| Operation | Command | Notes |
|---|---|---|
| List backlinks | `obsidian backlinks vault=CodeDocs path="..." format=json` | What links to this file |
| Count backlinks | `obsidian backlinks vault=CodeDocs path="..." total` | Count only |

---

## Plugin Dependencies & Format Conventions

### Obsidian Tasks Plugin — Emoji Format Reference

The Tasks plugin uses emoji signifiers on task lines. The AI must write tasks in this exact format:

**Dates:**
- `📅 YYYY-MM-DD` — Due date
- `⏳ YYYY-MM-DD` — Scheduled date (when you plan to work on it)
- `🛫 YYYY-MM-DD` — Start date (earliest you can begin)
- `➕ YYYY-MM-DD` — Created date
- `✅ YYYY-MM-DD` — Done date (auto-added when completing via Tasks plugin)
- `❌ YYYY-MM-DD` — Cancelled date

**Priority (one emoji, no value after it):**
- `🔺` — Highest
- `⏫` — High
- `🔼` — Medium
- `🔽` — Low
- `⏬` — Lowest

**Recurrence:**
- `🔁 every week` / `🔁 every month` / `🔁 every day` etc.

**Dependencies:**
- `🆔 abcd1234` — Task ID (for others to depend on)
- `⛔ abcd1234` — Depends on task with this ID

**Complete task line example:**
```markdown
- [ ] #task Fix timezone handling in shipping label generation 🔺 ➕ 2026-03-13 🛫 2026-03-14 📅 2026-05-08
```

**Completed task:**
```markdown
- [x] #task Fix timezone handling in shipping label generation 🔺 ➕ 2026-03-13 📅 2026-05-08 ✅ 2026-03-20
```

**Important rules:**
- All emoji signifiers go AFTER the task description text
- Order convention: priority → recurrence → created → start → scheduled → due
- `#task` tag is the global filter for Tasks plugin (configurable)
- Tasks plugin reads/writes these emoji in the actual markdown — they ARE the format

### Obsidian Tasks Plugin — Query Blocks

````markdown
```tasks
not done
due before next week
priority is above medium
path includes Projects/ShipFast
sort by priority
sort by due
short mode
```
````

### Dataview — Inline Fields on Tasks

```markdown
- [ ] #task Fix timezone handling [project:: ShipFast] [category:: bug] [severity:: critical] ⏫ ➕ 2026-03-13 📅 2026-05-08
```

Dataview understands Tasks emoji date shorthands natively (📅 → `due`, ⏳ → `scheduled`, 🛫 → `start`, ➕ → `created`, ✅ → `completion`). Priority emoji are NOT indexed by Dataview — use Tasks query language for priority filtering.

### Dataview — Query Blocks

````markdown
```dataview
TASK
FROM "Projects/ShipFast"
WHERE !completed AND category = "bug"
SORT due ASC
```
````

### When to Use Tasks Queries vs Dataview Queries

| Use Case | Tool | Why |
|---|---|---|
| Task dashboard (due dates, priorities) | Tasks plugin | Native priority support, `short mode` |
| Cross-reference tasks with other notes | Dataview | Joins across frontmatter + inline fields |
| MOC pages | Dataview | Groups pages by frontmatter fields |
| Task aggregations / statistics | Dataview JS | `dv.pages()` API for complex calculations |
| Recurring tasks | Tasks plugin | Native recurrence with auto-creation |
| Task dependencies | Tasks plugin | Native `🆔` / `⛔` support |

---

## Vault Structure (CodeDocs) — Hybrid: Projects + Knowledge

```
CodeDocs/
│
├── Projects/
│   ├── ShipFast/
│   │   ├── tasks.md                        # Tasks in emoji format
│   │   ├── dashboard.md                    # Tasks + Dataview queries
│   │   ├── glossary.md                     # Project-specific terminology
│   │   ├── decisions/
│   │   │   ├── 001-postgres-over-sqlite.md
│   │   │   └── 002-railway-over-vercel.md
│   │   ├── research/
│   │   │   ├── bring-api-booking-flow.md
│   │   │   └── headless-woocommerce-options.md
│   │   └── sessions/
│   │       ├── 2026-03-12-booking-endpoint.md
│   │       └── 2026-03-13-shipping-label-api.md
│   │
│   ├── Comfyballs-Store/
│   │   ├── tasks.md
│   │   ├── dashboard.md
│   │   ├── glossary.md
│   │   ├── decisions/
│   │   ├── research/
│   │   └── sessions/
│   │
│   └── _dashboard.md                       # Master dashboard — all projects overview
│
├── Knowledge/
│   ├── Learnings/
│   │   ├── TypeScript/
│   │   │   ├── Next.js/
│   │   │   │   └── 2026-03-13-server-actions-closure-gotcha.md
│   │   │   └── General/
│   │   ├── PHP/
│   │   │   ├── Laravel/
│   │   │   └── General/
│   │   ├── Python/
│   │   └── _index.md                       # MOC — Dataview TABLE grouped by language
│   │
│   ├── Patterns/
│   │   ├── TypeScript/
│   │   │   ├── Next.js/
│   │   │   └── General/
│   │   ├── PHP/
│   │   │   └── Laravel/
│   │   └── _index.md
│   │
│   └── Environment/
│       ├── Laravel/
│       │   └── servbay-php82-requirement.md
│       ├── Node/
│       ├── macOS/
│       └── _index.md
│
├── Glossary/                               # Shared domain terms across projects
│   ├── ecommerce.md                        # fulfillment, SKU, booking, etc.
│   └── shipping.md                         # carrier, tracking, label, manifest, etc.
│
├── General/
│   └── tasks.md                            # Tasks not tied to any project
│
└── Templates/
    ├── learning.md
    ├── task-list.md
    ├── decision.md
    ├── research.md
    ├── environment.md
    ├── session-handoff.md
    ├── pattern.md
    └── glossary-entry.md
```

**Why this structure:** Project-scoped artifacts (tasks, decisions, research, sessions, glossary) live together under `Projects/{name}/`. Knowledge artifacts (learnings, patterns, environment) outlive projects and are browsed by language/framework. The file tree sidebar immediately tells you where to go.

---

## Skill Specifications

### Skill 1: Code Learnings & Mistakes (`skills/learnings.md`)

**Trigger:** Auto-triggers when the AI identifies a fundamental mistake that cost significant time or a genuinely important learning. NOT for trivial typos or easily googleable things.

**Trigger threshold:**
- Mistake that took >15 min to debug, or would recur without documentation
- Surprising framework/language behavior contradicting reasonable expectations
- A pattern "everyone gets wrong the first time" in this stack
- A solution requiring deep source code reading or obscure docs

**CLI workflow:**
```bash
# 1. Check if language/framework folder exists
obsidian folder vault=CodeDocs path="Knowledge/Learnings/TypeScript/Next.js"

# 2. If not, it will be created implicitly by the create command

# 3. Create the learning note from template
obsidian create vault=CodeDocs \
  path="Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-closure-gotcha.md" \
  template="learning"

# 4. Set frontmatter properties
obsidian property:set vault=CodeDocs \
  path="Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-closure-gotcha.md" \
  name="language" value="TypeScript" type=text

obsidian property:set vault=CodeDocs \
  path="Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-closure-gotcha.md" \
  name="framework" value="Next.js" type=text

obsidian property:set vault=CodeDocs \
  path="Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-closure-gotcha.md" \
  name="severity" value="high" type=text

obsidian property:set vault=CodeDocs \
  path="Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-closure-gotcha.md" \
  name="tags" value="server-actions, closures, gotcha" type=list

# 5. Append the actual content (after template body)
obsidian append vault=CodeDocs \
  path="Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-closure-gotcha.md" \
  content="## What happened\n\nServer action closures capture stale state..."
```

**Alternatively** — if `create content=<text>` is more practical, skip the template and write the full note in one go:

```bash
obsidian create vault=CodeDocs \
  path="Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-closure-gotcha.md" \
  content="---\ntype: learning\ndate: 2026-03-13\nlanguage: TypeScript\nframework: Next.js\ntags: [server-actions, closures, gotcha]\nseverity: high\ncontext: Working on ShipFast shipping label generation\nrelated:\n  - \"[[Projects/ShipFast/decisions/001-postgres-over-sqlite]]\"\n---\n\n## What happened\n\n..."
```

**Note structure:**
- **What happened** — 2-3 sentences on the symptom/mistake
- **Why it happened** — Root cause, ideally with a code snippet
- **The fix / the learning** — What to do instead, with code
- **References** — Links to docs, issues, or stack overflow

---

### Skill 2: Task Management (`skills/tasks.md`)

**Trigger:** Auto-triggers when:
- The AI identifies something out of scope for the current session
- The user defers a task ("let's do that later", "add that to the backlog")
- The AI spots a TODO comment representing real work
- The user explicitly asks to add/update a task

**CLI workflow — adding a task:**
```bash
# 1. Check if project folder exists
obsidian folder vault=CodeDocs path="Projects/ShipFast"

# 2. If not, scaffold the project (see "Creating a New Project")

# 3. Read existing tasks to determine next short ID
obsidian read vault=CodeDocs path="Projects/ShipFast/tasks.md"

# 4. Append the new task
obsidian append vault=CodeDocs \
  path="Projects/ShipFast/tasks.md" \
  content="- [ ] #task SF-012 Fix timezone handling in shipping label generation [project:: ShipFast] [category:: bug] [severity:: critical] 🔺 ➕ 2026-03-13 📅 2026-05-08\n  - **Context:** Bring API returns timestamps in UTC but we're formatting with local timezone. Causes label dates to be off by 1 day for orders placed after 22:00 CET. See \`src/services/bring/booking.ts:142\`.\n  - **Refs:** [[Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-gotcha]] | [Bring API docs](https://developer.bring.com)"
```

**CLI workflow — completing a task:**
```bash
# 1. Find the task (get line number)
obsidian tasks vault=CodeDocs path="Projects/ShipFast" todo verbose

# 2. Mark it done using the native task command
obsidian task vault=CodeDocs path="Projects/ShipFast/tasks.md" line=5 done
```

**CLI workflow — reading tasks for /obs:do-something:**
```bash
# Get all open tasks as JSON for parsing
obsidian tasks vault=CodeDocs path="Projects/ShipFast" todo format=json
```

**Task entry format — Tasks emoji + Dataview inline fields:**

```markdown
- [ ] #task SF-012 Fix timezone handling in shipping label generation [project:: ShipFast] [category:: bug] [severity:: critical] 🔺 ➕ 2026-03-13 📅 2026-05-08
  - **Context:** Bring API returns timestamps in UTC but we're formatting with local timezone. Causes label dates to be off by 1 day for orders placed after 22:00 CET. See `src/services/bring/booking.ts:142`.
  - **Refs:** [[Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-gotcha]] | [Bring API docs](https://developer.bring.com)
```

**Field mapping:**

| Field | Where | Why |
|---|---|---|
| Priority | Tasks emoji (`🔺` `⏫` `🔼` `🔽` `⏬`) | Natively queryable by Tasks plugin |
| Due date | Tasks emoji (`📅 YYYY-MM-DD`) | Queryable by both Tasks and Dataview |
| Created date | Tasks emoji (`➕ YYYY-MM-DD`) | Auto-tracked |
| Start/Scheduled | Tasks emoji (`🛫` / `⏳`) | For deferred tasks |
| Project | Dataview inline field (`[project:: X]`) | Cross-project Dataview queries |
| Category | Dataview inline field (`[category:: bug]`) | Filterable in Dataview |
| Severity | Dataview inline field (`[severity:: critical]`) | Impact vs priority distinction |
| Short ID | Description text (`SF-012`) | Human-readable, searchable |
| `#task` | On the task line | Tasks plugin global filter |
| Context | Sub-bullet | Enough for a fresh session to act |
| References | Sub-bullet | Wikilinks + external URLs |

**Task rules:**
- `severity`: critical | high | medium | low
- `category`: bug | tech-debt | feature | refactor | performance | security | docs
- Due date: 8 weeks max from creation (default), adjustable
- Priority mapping: critical → `🔺`, high → `⏫`, medium → `🔼`, low → `🔽`
- Never delete tasks — mark done (`[x]` + `✅`) or cancelled (`[-]` + `❌`)

**Project dashboard** (`Projects/{Project}/dashboard.md`) — uses Tasks query blocks for priority-aware sorting and Dataview for category grouping. See templates/dashboards/.

**Master dashboard** (`Projects/_dashboard.md`) — queries across all projects using `path includes Projects`, with a DataviewJS block for per-project task counts.

---

### Skill 3: Research Notes (`skills/research.md`)

**Trigger:** When the AI performs substantial research (web searches, API investigation, documentation deep-dives) worth preserving.

**CLI workflow:**
```bash
obsidian create vault=CodeDocs \
  path="Projects/ShipFast/research/bring-api-booking-flow.md" \
  content="---\ntype: research\ndate: 2026-03-13\nproject: ShipFast\ntags: [bring-api, shipping, booking]\nstatus: active\nsources: []\nrelated: []\n---\n\n## Summary\n\n..."
```

**Note structure:** Summary → Key Findings → Open Questions → Sources → Decision Impact

---

### Skill 4: Architecture Decision Records (`skills/decisions.md`)

**Trigger:** When the AI makes, recommends, or encounters an architectural decision.

**CLI workflow:**
```bash
# 1. List existing decisions to get next number
obsidian files vault=CodeDocs folder="Projects/ShipFast/decisions"

# 2. Create the ADR
obsidian create vault=CodeDocs \
  path="Projects/ShipFast/decisions/003-next-js-over-remix.md" \
  content="---\ntype: decision\ndate: 2026-03-13\nproject: ShipFast\nstatus: accepted\ntags: [framework, architecture, decision]\n---\n\n## Context\n\n..."

# 3. If superseding, update the old ADR's status
obsidian property:set vault=CodeDocs \
  path="Projects/ShipFast/decisions/001-remix-for-frontend.md" \
  name="status" value="superseded" type=text

obsidian property:set vault=CodeDocs \
  path="Projects/ShipFast/decisions/001-remix-for-frontend.md" \
  name="superseded_by" value="[[Projects/ShipFast/decisions/003-next-js-over-remix]]" type=text
```

**Note structure:** Status → Context → Decision → Alternatives Considered → Consequences → Related

---

### Skill 5: Environment & Dependency Gotchas (`skills/environment.md`)

**Trigger:** Tricky environment setup, version pinning, dependency conflicts, platform-specific behavior.

**CLI workflow:** Create in `Knowledge/Environment/{Stack}/`. Note structure: Problem → Solution → Why → Versions.

---

### Skill 6: Session Handoff Notes (`skills/session-handoff.md`)

**Trigger:** Session ends, stopping point, or user says "let's wrap up".

**CLI workflow:** Create in `Projects/{Project}/sessions/`. Note structure: What was done → In progress → Blocked/Deferred → Key files touched → Context for next session.

---

### Skill 7: Code Patterns & Snippets (`skills/patterns.md`)

**Trigger:** Clean, reusable patterns worth saving as positive references.

**CLI workflow:** Create in `Knowledge/Patterns/{Language}/{Framework}/`. Note structure: When to use → The pattern (code) → Why it works → Variations.

---

### Skill 8: Project Glossary (`skills/glossary.md`)

**Trigger:** Project-specific terminology, abbreviations, or domain concepts.

**CLI workflow:**
```bash
# Read existing glossary, append new term in alphabetical position
obsidian read vault=CodeDocs path="Projects/ShipFast/glossary.md"
# Then either append or rewrite with the new term inserted
```

---

## Slash Commands

### `/obs:do-something`

**Purpose:** Prepare a milestone brief from your top-priority Obsidian tasks, ready to feed to `/gsd:new-milestone`.

This command does NOT invoke GSD directly. It reads, sorts, and formats tasks into a structured brief that you paste into GSD's milestone flow. One direction, no coupling.

**CLI workflow:**
```bash
# 1. Get all open tasks for the project as JSON
obsidian tasks vault=CodeDocs path="Projects/ShipFast" todo format=json

# 2. Parse JSON, sort by priority emoji (🔺 > ⏫ > 🔼 > 🔽 > ⏬), then due date
# 3. Respect dependencies: skip tasks with ⛔ pointing to uncompleted 🆔
# 4. Take top N tasks (default 5)
# 5. Output a formatted milestone brief to the chat
```

**Output example:**
```
📋 Milestone Brief — ShipFast (5 tasks)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. SF-008 [critical/bug] Add rate limiting to Bring API calls
   Currently no throttling, risk of API ban. See src/services/bring/client.ts

2. SF-011 [critical/bug] Fix timezone handling in label generation
   Off-by-one-day for CET evening orders. See src/services/bring/booking.ts:142

3. SF-015 [high/feature] Add pickup point selection to checkout flow
   Bring Pickup Point API integrated, needs UI

4. SF-018 [high/refactor] Extract shared Bring API auth into middleware
   Duplicated in 4 files

5. SF-020 [medium/tech-debt] Add error logging for failed booking attempts
   Currently silent failures

Relevant context:
- [[Projects/ShipFast/research/bring-api-booking-flow]]
- [[Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-gotcha]]

→ Copy this into /gsd:new-milestone to start the work cycle.
```

### `/obs:status`

**Purpose:** Quick project dashboard at session start.

**CLI workflow:**
```bash
# 1. Count and categorize open tasks
obsidian tasks vault=CodeDocs path="Projects/ShipFast" todo format=json

# 2. Get latest session handoff
obsidian files vault=CodeDocs folder="Projects/ShipFast/sessions"
# Read the most recent one
obsidian read vault=CodeDocs path="Projects/ShipFast/sessions/2026-03-13-shipping-label-api.md"

# 3. Get recent decisions
obsidian files vault=CodeDocs folder="Projects/ShipFast/decisions"

# 4. Search for overdue tasks (tasks with 📅 dates before today)
obsidian search:context vault=CodeDocs query="📅" path="Projects/ShipFast" format=json
```

**Output:**
```
📋 ShipFast Status
━━━━━━━━━━━━━━━━━━
Tasks: 1 🔺, 3 ⏫, 5 🔼, 2 🔽 (2 overdue)
Last session: 2026-03-12 — Implemented Bring booking endpoint
Recent decisions: #003 Railway over Vercel for deployment
Overdue: SF-008 Fix rate limiting (📅 2026-03-01), SF-011 Fix timezone handling (📅 2026-03-10)
```

### `/obs:review`

**Purpose:** Audit vault for stale, overdue, or outdated content.

**CLI workflow:**
```bash
# 1. Find overdue tasks across all projects
obsidian tasks vault=CodeDocs todo format=json
# Parse and filter: 📅 date < today

# 2. Find stale proposed decisions
obsidian search:context vault=CodeDocs query="status: proposed" path="Projects" format=json
# Check date — if >4 weeks old, flag

# 3. Find old environment notes
obsidian files vault=CodeDocs folder="Knowledge/Environment"
# Check file dates — if >6 months, flag

# 4. Present findings as a checklist
```

---

## Creating a New Project

When the AI encounters work for a project that doesn't have a folder yet, scaffold it silently:

```bash
# 1. Create the project task file from template
obsidian create vault=CodeDocs path="Projects/ShipFast/tasks.md" template="task-list"

# 2. Create the dashboard from template
obsidian create vault=CodeDocs path="Projects/ShipFast/dashboard.md" template="project-dashboard"
# Note: dashboard template needs {{project}} variable resolved — may need to use content= instead

# 3. Create the glossary
obsidian create vault=CodeDocs path="Projects/ShipFast/glossary.md" content="---\ntype: glossary\nproject: ShipFast\n---\n\n# ShipFast — Glossary\n"

# 4. Subdirectories are created implicitly when the first file is created in them
# (decisions/, research/, sessions/ don't need explicit creation)
```

---

## Cross-Cutting Concerns

### Linking Conventions

- **Knowledge → Projects:** Learnings link back to the project that triggered them via `related` frontmatter
- **Projects → Knowledge:** Task sub-bullets and decisions link to relevant learnings/patterns
- **Within Projects:** Decisions link to research, tasks link to decisions, session handoffs link to everything
- Use `[[wikilink]]` for internal, standard markdown for external URLs
- Tags: `#task` for Tasks plugin, `#decision` for ADRs, `#language/framework` for Knowledge

### Vault Initialization (`scripts/vault-init.sh`)

```bash
#!/bin/bash
VAULT="${1:-CodeDocs}"

# Create top-level structure
for dir in "Projects" "Knowledge/Learnings" "Knowledge/Patterns" "Knowledge/Environment" "General"; do
  obsidian create vault="$VAULT" path="$dir/.gitkeep" content="" 2>/dev/null
done

# Copy templates (assumes templates/ directory in plugin)
# ... template installation logic

# Create master dashboard
obsidian create vault="$VAULT" path="Projects/_dashboard.md" template="master-dashboard"

# Create Knowledge MOC files
obsidian create vault="$VAULT" path="Knowledge/Learnings/_index.md" content="---\ntype: moc\n---\n\n# Learnings\n\n\`\`\`dataview\nTABLE language, framework, severity, date\nFROM \"Knowledge/Learnings\"\nWHERE type = \"learning\"\nSORT date DESC\n\`\`\`"

obsidian create vault="$VAULT" path="Knowledge/Patterns/_index.md" content="---\ntype: moc\n---\n\n# Patterns\n\n\`\`\`dataview\nTABLE language, framework, date\nFROM \"Knowledge/Patterns\"\nWHERE type = \"pattern\"\nSORT date DESC\n\`\`\`"

obsidian create vault="$VAULT" path="Knowledge/Environment/_index.md" content="---\ntype: moc\n---\n\n# Environment Notes\n\n\`\`\`dataview\nTABLE stack, os, date\nFROM \"Knowledge/Environment\"\nWHERE type = \"environment\"\nSORT date DESC\n\`\`\`"

# Create general tasks file
obsidian create vault="$VAULT" path="General/tasks.md" template="task-list"

echo "Vault '$VAULT' initialized."
```

---

## Implementation Phases

### Phase 1: Foundation
1. Scaffold the plugin directory structure
2. Write `references/vault-structure.md` with hybrid layout
3. Write `references/linking-conventions.md`
4. Write `references/frontmatter-schemas.md`
5. Write `references/tasks-format.md`
6. Write `references/obsidian-cli.md` (based on the command table above)
7. Write `scripts/vault-init.sh`
8. Write all templates (learning, task-list, decision, research, environment, session-handoff, pattern, glossary-entry, dashboards)
9. Write the root `SKILL.md` router

### Phase 2: Core Skills + Dashboards
10. Implement `skills/tasks.md` — most frequently triggered
11. Implement auto-project-scaffolding logic
12. Implement `skills/learnings.md` — highest value
13. Implement `/obs:do-something` slash command
14. Test the CLI workflows end-to-end

### Phase 3: Context Skills
15. Implement `skills/decisions.md`
16. Implement `skills/research.md`
17. Implement `skills/session-handoff.md`

### Phase 4: Reference Skills
18. Implement `skills/environment.md`
19. Implement `skills/patterns.md`
20. Implement `skills/glossary.md`

### Phase 5: Commands & Polish
21. Implement `/obs:status`
22. Implement `/obs:review`
23. Test cross-linking between Projects/ and Knowledge/
24. Write eval test cases for trigger accuracy
25. Run trigger description optimization

### Phase 6: Knowledge Feedback Loop
26. Implement context-loading behavior in the router (lazy-load relevant Knowledge/ notes when entering a stack)
27. Add "Relevant prior knowledge" section to `/obs:do-something` output
28. Add Knowledge/ search to auto-project-scaffolding (pre-populate dashboard with relevant notes)
29. Add cross-project pattern detection to `/obs:review` (recurring learnings, duplicate env notes)
30. Implement shared glossary layer in `Knowledge/Glossary/`
31. Add stale knowledge detection to `/obs:review` (outdated framework versions, old env notes)

---

## GSD Integration

Obsidian-bridge and GSD are complementary but separate systems. Obsidian is the persistent knowledge base and task tracker that survives across projects and sessions. GSD is the execution engine for the current work cycle. They don't need to know about each other's internals.

### Integration philosophy: one direction, no sync

The temptation is to build bidirectional sync between GSD's `.planning/todos/`, `STATE.md`, `research/` and Obsidian's tasks, decisions, and research notes. Don't. That creates two sources of truth, coupling to GSD's internal file structure (which changes across versions), and a pile of edge cases to debug. Instead:

**Obsidian → GSD:** `/obs:do-something` prepares a milestone brief from Obsidian tasks. You copy it into `/gsd:new-milestone`. That's it.

**GSD → Obsidian:** At the end of a session, the session-handoff skill fires naturally (you say "let's wrap up" or the session ends). During handoff, the AI marks completed Obsidian tasks done and creates a session note. This doesn't parse GSD's files — it uses the AI's knowledge of what happened during the session.

### What each system owns

| Concern | Owner | Why |
|---|---|---|
| Long-term task backlog | Obsidian | Survives across milestones, projects, and tools |
| Current execution state | GSD | `.planning/ROADMAP.md`, `STATE.md`, phase plans |
| In-flight todos during a milestone | GSD | `todos/pending/` — scratchpad, not a task system |
| Architectural decisions | Obsidian | The decisions skill fires during coding, not by parsing GSD output |
| Research | Obsidian | The research skill fires when the AI does research, not by mirroring GSD's `.planning/research/` |
| Learnings & patterns | Obsidian | Fire naturally during coding sessions |
| Session context for next time | Obsidian | Session handoff notes in `Projects/{name}/sessions/` |

### The two touch points

**1. `/obs:do-something` — before a milestone**

Reads Obsidian tasks, sorts by priority and due date, outputs a formatted brief. You paste it into `/gsd:new-milestone`. GSD takes over from there with its own questioning → research → requirements → roadmap flow.

**2. Session handoff — after work is done**

When you wrap up (whether mid-milestone or after `/gsd:complete-milestone`), the session-handoff skill:
- Asks what was completed and marks those Obsidian tasks done via `obsidian task done`
- Creates a session note in `Projects/{name}/sessions/`
- If the AI identified learnings or decisions during the session, those skills already fired separately

No automated hooks. No GSD file parsing. No sync logic. The AI is the bridge — it was present for the work and knows what happened.

### What we deliberately don't build

- **Bidirectional todo sync** — GSD's `todos/pending/` is a scratchpad for in-flight work, not a task system. If something from there matters, the task skill adds it to Obsidian when the AI notices it.
- **Auto-capture of GSD decisions into Obsidian ADRs** — If a decision matters, the decisions skill triggers during the session. Parsing `STATE.md` after the fact adds coupling for no value.
- **Mirroring GSD research to Obsidian** — Same logic. The research skill captures research when it happens.
- **`/obs:do-task` → `/gsd:quick` wrapper** — Just run `/gsd:quick` directly. A wrapper saves 10 seconds while adding a command to maintain.
- **GSD state in `/obs:status`** — Couples the status command to GSD's `.planning/` structure. You can see GSD's statusline in your terminal already.


---

## Long-Term & Cross-Project Value

The plugin's lasting value isn't in any single skill — it's in the knowledge that accumulates across projects and sessions. Without deliberate design, Knowledge/ becomes a write-only archive. These mechanisms turn it into an active feedback loop.

### 1. Context loading at session start

Skills currently only write to Obsidian. They also need a **read path**. When the AI starts working in a stack, it should search Knowledge/ for relevant prior art before writing code.

**Behavior:** Add a context-loading step to the router SKILL.md (or a dedicated `skills/context-load.md`). At the start of a session — or when the AI first touches a language/framework it hasn't used yet in this session — it:

```bash
# Search for learnings in the current stack
obsidian search vault=CodeDocs query="type: learning" path="Knowledge/Learnings/TypeScript/Next.js" format=json

# Search for patterns
obsidian search vault=CodeDocs query="type: pattern" path="Knowledge/Patterns/TypeScript/Next.js" format=json

# Search for environment gotchas
obsidian search vault=CodeDocs query="type: environment" path="Knowledge/Environment/Node" format=json

# If working on a specific project, also load its glossary and recent decisions
obsidian read vault=CodeDocs path="Projects/ShipFast/glossary.md"
obsidian files vault=CodeDocs folder="Projects/ShipFast/decisions"
```

The AI reads the most relevant notes (not all of them — just the ones matching the current stack and project) and holds them as context. This is what closes the loop: you captured a timezone gotcha three months ago, and when you're next working on datetime code, the AI already knows about it.

**Trigger:** This should be lightweight. Don't load 50 notes at session start. Instead, lazy-load: when the AI is about to work on a file involving Bring API calls, *that's* when it checks `Knowledge/Learnings/` for Bring-related notes. Tag-based search (`obsidian search query="#bring-api"`) keeps it targeted.

### 2. Cross-project knowledge surfacing

Learnings and patterns are filed by language/framework under Knowledge/, not by project. This is already the right structure for cross-project reuse. But the AI needs to actively surface relevant knowledge when starting a new project.

**Behavior in `/obs:do-something`:** When preparing a milestone brief, also search Knowledge/ for learnings and patterns related to the tasks' categories and tags. Include a "Relevant prior knowledge" section in the brief:

```
Relevant prior knowledge:
- [[Knowledge/Learnings/TypeScript/Next.js/2026-01-15-bring-api-rate-limits]] — hit rate limits before, need backoff
- [[Knowledge/Patterns/TypeScript/Next.js/api-client-with-retry]] — reusable retry pattern
- [[Knowledge/Environment/Node/node20-fetch-timeout-default]] — default fetch timeout is too low for Bring
```

This means when you paste the brief into `/gsd:new-milestone`, GSD's planning phase has access to your accumulated knowledge about the relevant stack and domain.

**Behavior in `/obs:status`:** When showing project status, include a count of relevant knowledge notes:

```
Knowledge: 8 learnings, 3 patterns, 2 env notes for TypeScript/Next.js
```

This reminds you the knowledge base exists and has relevant content.

### 3. Decision portability across projects

Decisions live under `Projects/{name}/decisions/` because they're made in a project context. But many decisions are reusable — "chose Railway over Vercel for Next.js" is relevant to any future Next.js project.

**Behavior:** When the decisions skill creates an ADR, it should add stack-level tags (e.g., `#typescript/next-js`, `#deployment`, `#infrastructure`) in addition to project tags. This makes them searchable across projects.

The context-loading step (point 1) should also search decisions:

```bash
obsidian search vault=CodeDocs query="#typescript/next-js #deployment" path="Projects" format=json
```

This finds decisions from *any* project that are relevant to the current stack and concern.

### 4. Recurring problem detection in `/obs:review`

The review command currently checks for overdue tasks and stale content. It should also detect patterns across the knowledge base.

**Cross-project pattern detection:**
- Search for learnings with similar tags across different projects (e.g., two "timezone" learnings from two different projects → suggest consolidating into a single authoritative reference)
- Search for environment notes about the same tool/version across projects (e.g., two notes about ServBay PHP version → merge into one)

**Recurring pain point detection:**
- If learnings about the same framework have similar `severity: high` tags appearing repeatedly, flag it: "You've captured 4 high-severity learnings about Next.js server actions across 3 projects. Consider creating a consolidated patterns/anti-patterns guide."

**Stale knowledge detection:**
- Check if learnings reference specific framework versions that are now outdated
- Check if environment notes reference tool versions older than 6 months

This turns `/obs:review` from a task hygiene tool into a knowledge quality tool.

### 5. Project onboarding from accumulated knowledge

When auto-scaffolding a new project (see "Creating a New Project"), the plugin should search for relevant existing knowledge and pre-populate the project dashboard with links:

```bash
# Detect stack from package.json, composer.json, etc. in cwd
# Search Knowledge/ for matching stack
obsidian search vault=CodeDocs query="type: learning" path="Knowledge/Learnings/TypeScript/Next.js" format=json
obsidian search vault=CodeDocs query="type: pattern" path="Knowledge/Patterns/TypeScript/Next.js" format=json
obsidian search vault=CodeDocs query="type: environment" path="Knowledge/Environment/Node" format=json

# Search for relevant decisions from past projects
obsidian search vault=CodeDocs query="#typescript/next-js" path="Projects" format=json
```

Add a "Relevant Knowledge" section to the new project's `dashboard.md`:

````markdown
## Relevant Knowledge (auto-populated)
```dataview
TABLE date, severity
FROM "Knowledge/Learnings/TypeScript/Next.js"
WHERE type = "learning"
SORT date DESC
LIMIT 10
```
````

This means every new project starts with the accumulated wisdom from all previous projects in the same stack. Day one of a new Next.js project already knows about your timezone gotchas, your API retry patterns, and your deployment decisions.

### 6. Shared glossary layer

Per-project glossaries work for project-specific terms. But domain terms shared across projects (e.g., "fulfillment", "SKU", "booking" across all Comfyballs/shipping projects) should be linked or centralized.

**Approach:** Add a `Knowledge/Glossary/` directory for domain-level terms that span projects. Per-project glossaries link to these shared definitions rather than duplicating them:

```markdown
## F

**Fulfillment** — See [[Knowledge/Glossary/ecommerce#Fulfillment]] for the general definition. In ShipFast specifically, fulfillment also triggers Bring label generation.
```

The glossary skill should check both `Projects/{name}/glossary.md` and `Knowledge/Glossary/` before adding a new term, to avoid duplication.

### Summary: the feedback loops

| Input | Process | Output |
|---|---|---|
| Coding sessions | Skills auto-capture learnings, patterns, decisions, env notes | Knowledge/ grows |
| Starting a session | Context loading searches Knowledge/ for the current stack | AI avoids known pitfalls |
| `/obs:do-something` | Includes relevant Knowledge/ links in the milestone brief | GSD planning has prior knowledge |
| `/obs:review` | Cross-references Knowledge/ across projects | Consolidation suggestions, stale knowledge flags |
| New project scaffolding | Searches Knowledge/ for matching stack | Dashboard pre-populated with relevant notes |
| Domain terms | Shared glossary layer + per-project glossary | Consistent vocabulary across projects |

The key insight: **every skill should both write to and read from Knowledge/**. Write-only is an archive. Read-write is institutional memory.

---

## Context Budget & Loading Strategy

The context-loading mechanisms above are worthless if they eat half the context window. Claude Code sessions have finite context, GSD's whole architecture is built around keeping subagent contexts clean, and stuffing 30 knowledge notes into memory at session start defeats both.

### Hard limits

| Operation | Budget | Rationale |
|---|---|---|
| Context loading (session/stack) | Max 5 notes, ~2,500 tokens total | Enough for the most critical gotchas, not a literature review |
| `/obs:do-something` knowledge section | Max 3 notes referenced (titles + one-line summaries only) | The brief is for GSD's planning phase — links are enough, full content isn't needed |
| `/obs:status` knowledge count | Zero notes loaded — just counts | "8 learnings for TypeScript/Next.js" is metadata, not content |
| Individual skill reads (e.g., checking for duplicate learnings) | Max 1-2 notes | Just enough to avoid duplicating an existing note |

### Three-tier loading strategy

**Tier 1: Counts only (zero context cost)**

Most knowledge references should be counts or existence checks. "There are 8 learnings about Next.js server actions" costs almost nothing and tells the AI the knowledge exists.

```bash
obsidian search vault=CodeDocs query="server-actions" path="Knowledge/Learnings/TypeScript/Next.js" total
# Returns: 8
```

**Tier 2: Titles + frontmatter (low context cost, ~50-100 tokens per note)**

When the AI needs to decide *which* notes are relevant, it reads titles and frontmatter, not full content. The `obsidian search` command returns file names and paths. The AI can also read just the frontmatter via `obsidian properties`:

```bash
obsidian search vault=CodeDocs query="server-actions" path="Knowledge/Learnings/TypeScript/Next.js" format=json limit=10
# Returns file paths + match context — enough to pick the top 3-5 most relevant
```

**Tier 3: Full note read (high context cost, ~200-500 tokens per note)**

Only when the AI is about to work on something directly related. Not at session start — at the moment it matters. "I'm about to write a server action that calls the Bring API" → read the 1-2 most relevant learnings in full.

```bash
obsidian read vault=CodeDocs path="Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-closure-gotcha.md"
```

### When to load (lazy, not eager)

Don't load knowledge at session start. Load it at the moment it becomes relevant:

- **About to write code in a framework?** → Tier 1 check: "any learnings for this framework?" If yes and the task is non-trivial, Tier 2 to pick the most relevant, then Tier 3 for at most 2-3 notes.
- **About to set up an environment?** → Tier 2 scan of `Knowledge/Environment/` for the relevant stack. Read the 1-2 most relevant.
- **About to make an architectural decision?** → Tier 2 scan of past decisions with matching tags. Read 1-2 if directly relevant.
- **About to add a glossary term?** → Tier 1 check for existing term (avoid duplicates). Only read if it exists.

The router SKILL.md should instruct the AI to check Knowledge/ *before doing the work*, not at session start. This keeps context usage proportional to what's actually needed.

### What this means for note structure

Learnings, patterns, and environment notes should be written with the assumption that often only the **title and frontmatter** will be loaded. This means:

- **Titles must be descriptive.** "Server actions closure gotcha" is useful at Tier 2. "Bug fix" is not.
- **Frontmatter tags must be specific.** `[server-actions, closures, bring-api]` lets Tier 1/2 filtering work well. `[typescript]` alone is too broad.
- **The first sentence of the note should be a TL;DR.** If the AI does read the note, the first line gives the essential insight. The rest is supporting detail.

### Interaction with GSD

GSD spawns subagents with fresh 200K context windows. The obsidian-bridge context loading happens in the *main session*, not in subagents. This is fine — the main session is where the AI decides what to work on and prepares briefs. Subagents get their context from GSD's plan files, not from Obsidian.

The one exception is `/obs:do-something`: the milestone brief it produces includes Knowledge/ links (Tier 2 — titles and one-line summaries). When you paste this into `/gsd:new-milestone`, GSD's planning phase can reference those links. The actual note content stays in Obsidian — GSD doesn't need to read it, the AI just needs to know it exists and what it says in summary.


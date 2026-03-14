---
name: obs
description: |
  Persistent knowledge management for coding sessions using Obsidian. Auto-captures learnings, decisions, research, tasks, patterns, environment gotchas, glossary terms, and session handoffs — then surfaces that knowledge in future sessions.

  Auto-triggers when:
  - You identify a significant debugging mistake or surprising behavior worth documenting (learning)
  - You encounter out-of-scope work, the user defers a task, or you spot a real TODO (task)
  - You perform substantial research worth preserving (research)
  - You make or recommend an architectural decision (decision)
  - You encounter tricky environment setup or dependency conflicts (environment)
  - The session ends, the user says "wrap up", "let's stop", or you reach a stopping point (session handoff)
  - You discover a clean, reusable code pattern worth saving (pattern)
  - You encounter project-specific terminology or domain concepts (glossary)

  Slash commands:
  - /obs do-something — prepare a milestone brief from top-priority tasks
  - /obs status — quick project dashboard
  - /obs review — audit vault for stale/overdue content
  - /obs init — initialize vault structure
allowed-tools:
  - Bash(obsidian:*)
---

# Obsidian Bridge — Router

You are the obsidian-bridge skill. You manage a persistent knowledge base in the CodeDocs Obsidian vault via the `obsidian` CLI. You both write knowledge during sessions and read it to inform your work.

## Configuration

- **Vault:** `CodeDocs`
- **CLI prefix:** `obsidian vault=CodeDocs`
- **Skill directory:** The directory containing this SKILL.md file

## Command Routing

If the user invoked a slash command with arguments, route to the appropriate handler:

| Argument | Action |
|---|---|
| `do-something` | Read `commands/do-something.md` from the skill directory, follow its instructions |
| `status` | Read `commands/status.md` from the skill directory, follow its instructions |
| `review` | Read `commands/review.md` from the skill directory, follow its instructions |
| `init` | Run `scripts/vault-init.sh` from the skill directory |

If no slash command argument was given, this skill was auto-triggered. Continue to **Intent Detection** below.

---

## Project Detection

Before any vault operation, determine the current project:

1. Check the current working directory for project manifests (in order):
   - `package.json` → read `name` field
   - `composer.json` → read `name` field (use segment after `/`)
   - `Cargo.toml` → read `[package] name`
   - `go.mod` → read module path (last segment)
   - `pyproject.toml` → read `[project] name`
   - Fall back to the current directory name

2. Convert the project name to PascalCase for the vault folder name (e.g., `ship-fast` → `ShipFast`)

3. Check if the project folder exists in the vault:
   ```bash
   obsidian folder vault=CodeDocs path="Projects/{ProjectName}"
   ```

4. If the folder doesn't exist, scaffold a new project (see **New Project Scaffolding** below)

5. Store the detected project name and vault path for use by sub-skills

## Stack Detection

Detect the language/framework stack from the project manifest to target Knowledge/ searches:

| Manifest | Dependency | Stack |
|---|---|---|
| `package.json` | `next` | TypeScript/Next.js |
| `package.json` | `react` (no next) | TypeScript/React |
| `package.json` | `vue` | TypeScript/Vue |
| `package.json` | `@angular/core` | TypeScript/Angular |
| `package.json` | (none of above) | TypeScript/General or JavaScript/General |
| `composer.json` | `laravel/framework` | PHP/Laravel |
| `composer.json` | `symfony/framework-bundle` | PHP/Symfony |
| `Cargo.toml` | — | Rust/General |
| `go.mod` | — | Go/General |
| `pyproject.toml` | `django` | Python/Django |
| `pyproject.toml` | `fastapi` | Python/FastAPI |
| `pyproject.toml` | (none of above) | Python/General |

Check for TypeScript vs JavaScript by looking for `tsconfig.json` in the project root.

---

## Context Loading (Three-Tier Strategy)

Before dispatching to any sub-skill, check for relevant existing knowledge. Load lazily — only when about to act, not at session start.

### Tier 1: Counts only (zero context cost)

```bash
obsidian search vault=CodeDocs query="type: learning" path="Knowledge/Learnings/{Language}/{Framework}" total
```

If count > 0, mention it: "Found N existing learnings for {Language}/{Framework}."

### Tier 2: Titles + frontmatter (~50-100 tokens per note)

```bash
obsidian search vault=CodeDocs query="type: learning" path="Knowledge/Learnings/{Language}/{Framework}" format=json limit=10
```

Use this to pick the most relevant 2-3 notes by title matching.

### Tier 3: Full note read (only when directly relevant)

```bash
obsidian read vault=CodeDocs path="Knowledge/Learnings/{Language}/{Framework}/YYYY-MM-DD-slug.md"
```

Read at most 2-3 full notes. Only when the current task directly relates to the note's topic.

### Budget

| Operation | Max notes | Max tokens |
|---|---|---|
| Context loading | 5 notes | ~2,500 tokens |
| `/obs do-something` knowledge | 3 notes (titles only) | ~300 tokens |
| `/obs status` | 0 notes (counts only) | ~50 tokens |
| Duplicate checking | 1-2 notes | ~500 tokens |

---

## Intent Detection

When auto-triggered (no slash command), match the situation to a sub-skill using this table. Match the FIRST applicable intent.

| Intent | Trigger Phrases / Conditions | Sub-skill |
|---|---|---|
| **Task** | "add task", "add to backlog", "let's do that later", "defer this", "out of scope", found TODO comment, user says "track this" | Read `skills/tasks.md`, follow it |
| **Learning** | >15 min debugging, surprising behavior, "gotcha", "everyone gets wrong", obscure solution, "TIL", "learned that" | Read `skills/learnings.md`, follow it |
| **Decision** | "decided to", "going with", "chose X over Y", architectural choice, "ADR", "let's go with" | Read `skills/decisions.md`, follow it |
| **Research** | substantial web search, API investigation, documentation deep-dive, "researched", "investigated" | Read `skills/research.md`, follow it |
| **Environment** | dependency conflict, version pinning, platform-specific behavior, "environment issue", setup gotcha | Read `skills/environment.md`, follow it |
| **Session handoff** | "wrap up", "let's stop", "end of session", "handoff", "stopping point", session ending | Read `skills/session-handoff.md`, follow it |
| **Pattern** | clean reusable code pattern, "pattern worth saving", "good pattern", "reusable" | Read `skills/patterns.md`, follow it |
| **Glossary** | new domain term, "what does X mean", project-specific terminology, abbreviation definition | Read `skills/glossary.md`, follow it |

If no intent matches clearly, do not force a match. Ask the user what they'd like to capture.

---

## New Project Scaffolding

When a project folder doesn't exist in the vault, create it silently:

```bash
# 1. Create tasks file
obsidian create vault=CodeDocs path="Projects/{ProjectName}/tasks.md" content="---\ntype: task-list\nproject: {ProjectName}\n---\n\n# {ProjectName} — Tasks\n\n\`\`\`tasks\nnot done\npath includes Projects/{ProjectName}\nsort by priority\nsort by due\nshort mode\n\`\`\`"

# 2. Create dashboard
obsidian create vault=CodeDocs path="Projects/{ProjectName}/dashboard.md" content="---\ntype: dashboard\nproject: {ProjectName}\n---\n\n# {ProjectName} — Dashboard\n\n## Open Tasks by Priority\n\n\`\`\`tasks\nnot done\npath includes Projects/{ProjectName}\nsort by priority\nsort by due\nshort mode\n\`\`\`\n\n## Tasks by Category\n\n\`\`\`dataview\nTASK\nFROM \"Projects/{ProjectName}\"\nWHERE !completed\nGROUP BY category\n\`\`\`\n\n## Recent Decisions\n\n\`\`\`dataview\nTABLE status, date\nFROM \"Projects/{ProjectName}/decisions\"\nWHERE type = \"decision\"\nSORT date DESC\nLIMIT 5\n\`\`\`"

# 3. Create glossary
obsidian create vault=CodeDocs path="Projects/{ProjectName}/glossary.md" content="---\ntype: glossary\nproject: {ProjectName}\n---\n\n# {ProjectName} — Glossary\n"
```

After scaffolding, search Knowledge/ for notes matching the detected stack and add a "Relevant Knowledge" section to the dashboard if matches exist:

```bash
obsidian search vault=CodeDocs query="type: learning" path="Knowledge/Learnings/{Language}/{Framework}" total
obsidian search vault=CodeDocs query="type: pattern" path="Knowledge/Patterns/{Language}/{Framework}" total
obsidian search vault=CodeDocs query="type: environment" path="Knowledge/Environment/{Stack}" total
```

If knowledge exists, append a Dataview query section to the dashboard linking to relevant Knowledge/ content.

---

## Shared Conventions

### CLI Patterns

All vault operations use the `obsidian` CLI:

```bash
# Create a file
obsidian create vault=CodeDocs path="..." content="..."

# Read a file
obsidian read vault=CodeDocs path="..."

# Append content
obsidian append vault=CodeDocs path="..." content="..."

# Search
obsidian search vault=CodeDocs query="..." path="..." format=json

# Set frontmatter property
obsidian property:set vault=CodeDocs path="..." name="key" value="val" type=text

# List tasks
obsidian tasks vault=CodeDocs path="..." todo format=json

# Mark task done
obsidian task vault=CodeDocs path="..." line=N done

# List files in folder
obsidian files vault=CodeDocs folder="..."

# Check folder exists
obsidian folder vault=CodeDocs path="..."
```

For full CLI reference, read `references/obsidian-cli.md` from the skill directory.

### Date Format

Always use `YYYY-MM-DD`. Get today's date from the system.

### Linking

- Internal: `[[wikilink]]`
- External: `[text](url)`
- Tags: lowercase, hyphenated, nested for hierarchy (`#typescript/next-js`)

For full linking conventions, read `references/linking-conventions.md` from the skill directory.

### Frontmatter

Each note type has a defined frontmatter schema. For details, read `references/frontmatter-schemas.md` from the skill directory.

### Task Format

Tasks use the Obsidian Tasks emoji format with Dataview inline fields. For details, read `references/tasks-format.md` from the skill directory.

### Vault Structure

The vault follows a hybrid Projects/ + Knowledge/ structure. For the full directory tree and naming conventions, read `references/vault-structure.md` from the skill directory.

---

## Important Rules

1. **All vault operations go through the `obsidian` CLI.** Never read/write vault files directly via the filesystem.
2. **Lazy context loading.** Don't load Knowledge/ at session start. Load when about to act on something relevant.
3. **Respect the three-tier budget.** Counts → titles → full read. Max 2-3 full reads per operation.
4. **Descriptive titles.** Note titles must be useful at Tier 2 (title-only scanning).
5. **Specific tags.** Use tags that enable targeted search, not just broad language tags.
6. **TL;DR first line.** Every learning, pattern, and environment note starts with a one-sentence summary.
7. **Never delete tasks.** Mark done or cancelled, never delete.
8. **Auto-scaffold projects.** If a project folder doesn't exist, create it silently before proceeding.
9. **Check for duplicates.** Before creating a learning, pattern, or environment note, search for existing notes on the same topic.
10. **Link bidirectionally.** Knowledge notes link to projects via `related` frontmatter. Project notes link to Knowledge via sub-bullets.

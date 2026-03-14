# Task Management Skill

You are handling a task management operation. The router has already detected the project and stack.

## When This Triggers

- The AI identifies something out of scope for the current session
- The user defers a task ("let's do that later", "add that to the backlog")
- The AI spots a TODO comment representing real work
- The user explicitly asks to add, update, or complete a task

## Adding a Task

### Step 1: Ensure project exists

The router handles project scaffolding. If the project folder exists, proceed. If not, the router will have created it.

For non-project tasks, use `General/tasks.md`.

### Step 2: Determine the task's short ID

Read the existing tasks file to find the next available ID:

```bash
obsidian read vault=CodeDocs path="Projects/{ProjectName}/tasks.md"
```

Parse existing task IDs (format: `{PREFIX}-{NNN}`) and increment. The prefix is 2-3 uppercase letters derived from the project name (e.g., ShipFast → `SF`, ComfyballsStore → `CS`).

If this is the first task, start at `{PREFIX}-001`.

### Step 3: Map priority and fields

| User intent | Priority emoji | Severity inline field |
|---|---|---|
| Critical / urgent / blocking | `🔺` | `[severity:: critical]` |
| High / important | `⏫` | `[severity:: high]` |
| Medium / normal (default) | `🔼` | `[severity:: medium]` |
| Low / nice-to-have | `🔽` | `[severity:: low]` |

| Category | When to use |
|---|---|
| `bug` | Something is broken |
| `tech-debt` | Code quality issue |
| `feature` | New functionality |
| `refactor` | Restructuring without behavior change |
| `performance` | Speed or resource optimization |
| `security` | Security concern |
| `docs` | Documentation needed |

### Step 4: Compose and append the task

```bash
obsidian append vault=CodeDocs path="Projects/{ProjectName}/tasks.md" content="- [ ] #task {PREFIX}-{NNN} {description} [project:: {ProjectName}] [category:: {category}] [severity:: {severity}] {priority_emoji} ➕ {today} 📅 {due_date}\n  - **Context:** {context_about_why_and_where}\n  - **Refs:** {wikilinks_and_urls}"
```

**Due date default:** 8 weeks from today, unless the user specifies otherwise.

### Step 5: Confirm to the user

Tell the user what was added:
```
Added task {PREFIX}-{NNN}: {description} ({priority}, {category}) to {ProjectName}
```

## Completing a Task

### Step 1: Find the task

```bash
obsidian tasks vault=CodeDocs path="Projects/{ProjectName}" todo verbose
```

Match the task by short ID, description, or line number.

### Step 2: Mark it done

```bash
obsidian task vault=CodeDocs path="Projects/{ProjectName}/tasks.md" line={N} done
```

### Step 3: Confirm

Tell the user: `Completed task {PREFIX}-{NNN}: {description}`

## Updating a Task

To update a task's priority, due date, or other fields, read the full tasks file, identify the line, and use the approach most appropriate:
- For simple status changes: use `obsidian task ... done` or `obsidian task ... toggle`
- For content changes: read the file, identify the exact line content, and rewrite using `obsidian delete` + `obsidian create` or by reading and rewriting the full file

## Checking for Related Knowledge

Before adding a task, do a Tier 1 check for related knowledge:

```bash
obsidian search vault=CodeDocs query="{relevant_keyword}" path="Knowledge" total
```

If relevant notes exist, mention them in the task's `**Refs:**` sub-bullet.

## Non-Project Tasks

For tasks not tied to any specific project:

```bash
obsidian append vault=CodeDocs path="General/tasks.md" content="- [ ] #task GEN-{NNN} {description} [category:: {category}] [severity:: {severity}] {priority_emoji} ➕ {today} 📅 {due_date}\n  - **Context:** {context}"
```

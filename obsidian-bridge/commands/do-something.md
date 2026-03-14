# /obs do-something — Milestone Brief from Tasks

Prepare a milestone brief from the project's top-priority Obsidian tasks, formatted for `/gsd:new-milestone`.

This command does NOT invoke GSD. It reads, sorts, and formats tasks into a structured brief.

## Step 1: Get Open Tasks

```bash
obsidian tasks vault=CodeDocs path="Projects/{ProjectName}" todo format=json
```

If no project is detected, ask the user which project to use. List available projects:

```bash
obsidian folders vault=CodeDocs folder="Projects"
```

## Step 2: Parse and Sort Tasks

Parse the JSON task output. Sort by:

1. **Priority** (highest first): `🔺` > `⏫` > `🔼` > `🔽` > `⏬` > (no priority)
2. **Due date** (earliest first): parse `📅 YYYY-MM-DD`

### Dependency Filtering

Check for dependency chains:
- Tasks with `⛔ {id}` depend on the task with `🆔 {id}`
- If the depended-on task is NOT completed, skip the blocked task
- Note blocked tasks separately in the output

## Step 3: Select Top N Tasks

Take the top N tasks (default: 5). The user can specify a different number.

## Step 4: Search for Relevant Knowledge

Do a Tier 2 search for knowledge related to the selected tasks' topics:

```bash
obsidian search vault=CodeDocs query="{task_keywords}" path="Knowledge" format=json limit=5
```

Pick the top 3 most relevant notes by title match. Include only titles and one-line summaries (from the TL;DR line if available).

## Step 5: Format the Brief

Output the milestone brief in this format:

```
📋 Milestone Brief — {ProjectName} ({N} tasks)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. {ID} [{severity}/{category}] {description}
   {context sub-bullet content}

2. {ID} [{severity}/{category}] {description}
   {context sub-bullet content}

3. ...

{If blocked tasks exist:}
⛔ Blocked tasks (dependencies not met):
- {ID} {description} — blocked by {dependency_id}

Relevant prior knowledge:
- [[Knowledge/path/to/note]] — {TL;DR or title}
- [[Knowledge/path/to/note]] — {TL;DR or title}

→ Copy this into /gsd:new-milestone to start the work cycle.
```

## Edge Cases

- **No tasks found:** Tell the user "No open tasks for {ProjectName}. Add tasks first with /obs or by describing work to defer."
- **Only low-priority tasks:** Include them but note it: "All remaining tasks are low priority."
- **All tasks blocked:** Show the dependency chain and suggest which blocking task to complete first.

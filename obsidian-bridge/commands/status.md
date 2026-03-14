# /obs status — Project Dashboard

Display a quick project status overview at session start.

## Step 1: Detect Project

Use the router's project detection. If no project is detected, list available projects:

```bash
obsidian folders vault=CodeDocs folder="Projects"
```

Ask the user which project to show status for.

## Step 2: Gather Task Data

```bash
obsidian tasks vault=CodeDocs path="Projects/{ProjectName}" todo format=json
```

Parse and categorize:
- Count by priority: `🔺`, `⏫`, `🔼`, `🔽`, `⏬`
- Identify overdue tasks: `📅` date < today
- Count total open tasks

## Step 3: Get Latest Session Handoff

```bash
obsidian files vault=CodeDocs folder="Projects/{ProjectName}/sessions"
```

Read the most recent session file (last alphabetically, since they're date-prefixed):

```bash
obsidian read vault=CodeDocs path="Projects/{ProjectName}/sessions/{latest}.md"
```

Extract the key summary: date, title, and "Context for next session" section.

## Step 4: Get Recent Decisions

```bash
obsidian files vault=CodeDocs folder="Projects/{ProjectName}/decisions"
```

List the most recent 3 decisions by filename (they're numbered sequentially).

## Step 5: Knowledge Counts

Get counts for the detected stack (Tier 1 only — zero content loaded):

```bash
obsidian search vault=CodeDocs query="type: learning" path="Knowledge/Learnings/{Language}/{Framework}" total
obsidian search vault=CodeDocs query="type: pattern" path="Knowledge/Patterns/{Language}/{Framework}" total
obsidian search vault=CodeDocs query="type: environment" path="Knowledge/Environment/{Stack}" total
```

## Step 6: Format Output

```
📋 {ProjectName} Status
━━━━━━━━━━━━━━━━━━━━━━

Tasks: {N🔺}, {N⏫}, {N🔼}, {N🔽} ({N overdue})
{If overdue: "Overdue: {ID} {title} (📅 {date}), ..."}

Last session: {date} — {title}
  → {one-line context for next session}

Recent decisions: #{NNN} {title}, #{NNN} {title}

Knowledge: {N} learnings, {N} patterns, {N} env notes for {Language}/{Framework}
```

## Edge Cases

- **No tasks:** "No open tasks for {ProjectName}."
- **No sessions:** "No session handoffs yet."
- **No decisions:** Omit the decisions line.
- **No knowledge:** Omit the knowledge line.
- **Project doesn't exist:** "Project {name} not found in vault. Run /obs init or start working to auto-scaffold."

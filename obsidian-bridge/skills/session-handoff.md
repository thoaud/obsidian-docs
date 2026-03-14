# Session Handoff Skill

You are creating a session handoff note to preserve context for the next session. The router has already detected the project.

## When This Triggers

- The user says "wrap up", "let's stop", "end of session", "stopping point"
- The session is ending naturally
- The user explicitly requests a handoff note

## Step 1: Gather Session Context

Walk through this checklist with the user (or fill from your knowledge of the session):

### What was done
- List completed work items from this session
- Be specific: "Implemented Bring booking endpoint" not "worked on API"

### In progress
- Work that was started but not finished
- Include current state and what remains

### Blocked / Deferred
- Items that couldn't be completed and why
- Items the user chose to defer

### Key files touched
- List files modified during this session with brief change descriptions

### Context for next session
- What the next session needs to know to pick up seamlessly
- Any gotchas, temporary state, or decisions that affect next steps

## Step 2: Check for Completed Tasks

Review what was accomplished and check if any Obsidian tasks can be marked done:

```bash
obsidian tasks vault=CodeDocs path="Projects/{ProjectName}" todo verbose
```

For each completed task, mark it done:

```bash
obsidian task vault=CodeDocs path="Projects/{ProjectName}/tasks.md" line={N} done
```

## Step 3: Create the Handoff Note

Generate the slug from the session's primary focus: `booking-endpoint`, `shipping-label-api`, `auth-refactor`.

```bash
obsidian create vault=CodeDocs path="Projects/{ProjectName}/sessions/{today}-{slug}.md" content="---\ntype: session-handoff\ndate: {today}\nproject: {ProjectName}\ntags: [{session_topics}]\ntasks_completed: [{completed_task_ids}]\ntasks_created: [{new_task_ids}]\nlearnings_created:\n  - \"[[Knowledge/Learnings/...]]\"\ndecisions_made:\n  - \"[[Projects/{ProjectName}/decisions/...]]\"\n---\n\n# {today} — {Session Title}\n\n## What was done\n\n- {completed_item_1}\n- {completed_item_2}\n\n## In progress\n\n- [ ] {in_progress_item}\n  - Current state: {description}\n  - Remaining: {what's left}\n\n## Blocked / Deferred\n\n- [ ] {blocked_item} — {reason}\n\n## Key files touched\n\n| File | Change |\n|---|---|\n| \`{path/to/file}\` | {description} |\n\n## Context for next session\n\n{essential context for continuing this work}"
```

## Step 4: Link to Session Artifacts

Include wikilinks to any learnings, decisions, or research notes created during this session in the frontmatter arrays.

## Step 5: Create New Tasks for Deferred Work

If the session identified work to defer, use the tasks skill to create new tasks:
- Each deferred item becomes a task with appropriate priority
- Link the task back to this session note in its `**Refs:**` sub-bullet

## Step 6: Confirm

```
Session handoff created: Projects/{ProjectName}/sessions/{today}-{slug}.md

Completed tasks: {list of marked-done task IDs}
New tasks created: {list of new task IDs}
Learnings captured: {count}
Decisions recorded: {count}

→ Next session can pick up from this handoff note.
```

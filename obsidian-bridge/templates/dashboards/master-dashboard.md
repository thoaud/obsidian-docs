---
type: dashboard
---

# Projects — Master Dashboard

## All Open Tasks by Priority

```tasks
not done
path includes Projects
sort by priority
sort by due
short mode
```

## Overdue Tasks (All Projects)

```tasks
not done
path includes Projects
due before today
sort by due
```

## Project Overview

```dataviewjs
const projects = dv.pages('"Projects"')
  .where(p => p.type === "task-list")
  .sort(p => p.project, 'asc');

for (const proj of projects) {
  const folder = proj.file.folder;
  const tasks = dv.pages(`"${folder}"`)
    .file.tasks
    .where(t => !t.completed);

  dv.header(3, proj.project || proj.file.name);
  dv.paragraph(`**Open tasks:** ${tasks.length}`);
}
```

## Recent Decisions (All Projects)

```dataview
TABLE project, status, date
FROM "Projects"
WHERE type = "decision"
SORT date DESC
LIMIT 10
```

## Knowledge Base Counts

```dataviewjs
const learnings = dv.pages('"Knowledge/Learnings"').where(p => p.type === "learning");
const patterns = dv.pages('"Knowledge/Patterns"').where(p => p.type === "pattern");
const envNotes = dv.pages('"Knowledge/Environment"').where(p => p.type === "environment");

dv.paragraph(`📚 **Learnings:** ${learnings.length} | 🧩 **Patterns:** ${patterns.length} | 🔧 **Environment:** ${envNotes.length}`);
```

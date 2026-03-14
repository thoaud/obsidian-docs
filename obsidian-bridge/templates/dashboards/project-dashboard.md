---
type: dashboard
project: "{{title}}"
---

# {{title}} — Dashboard

## Open Tasks by Priority

```tasks
not done
path includes Projects/{{title}}
sort by priority
sort by due
short mode
```

## Overdue Tasks

```tasks
not done
path includes Projects/{{title}}
due before today
sort by due
```

## Tasks by Category

```dataview
TASK
FROM "Projects/{{title}}"
WHERE !completed
GROUP BY category
```

## Recent Decisions

```dataview
TABLE status, date
FROM "Projects/{{title}}/decisions"
WHERE type = "decision"
SORT date DESC
LIMIT 5
```

## Active Research

```dataview
TABLE status, date
FROM "Projects/{{title}}/research"
WHERE type = "research" AND status = "active"
SORT date DESC
```

## Recent Sessions

```dataview
TABLE date
FROM "Projects/{{title}}/sessions"
WHERE type = "session-handoff"
SORT date DESC
LIMIT 5
```

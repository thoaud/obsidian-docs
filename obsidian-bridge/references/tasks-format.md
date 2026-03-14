# Tasks Format Reference

## Obsidian Tasks — Emoji Format

Task lines use emoji signifiers AFTER the description text.

### Date Signifiers

| Emoji | Meaning | Format |
|---|---|---|
| `📅` | Due date | `📅 YYYY-MM-DD` |
| `⏳` | Scheduled date (when you plan to work on it) | `⏳ YYYY-MM-DD` |
| `🛫` | Start date (earliest you can begin) | `🛫 YYYY-MM-DD` |
| `➕` | Created date | `➕ YYYY-MM-DD` |
| `✅` | Done date (auto-added on completion) | `✅ YYYY-MM-DD` |
| `❌` | Cancelled date | `❌ YYYY-MM-DD` |

### Priority Signifiers

| Emoji | Priority | Mapping |
|---|---|---|
| `🔺` | Highest | severity: critical |
| `⏫` | High | severity: high |
| `🔼` | Medium | severity: medium |
| `🔽` | Low | severity: low |
| `⏬` | Lowest | (rarely used) |

### Dependencies

| Emoji | Meaning | Usage |
|---|---|---|
| `🆔 abcd1234` | Task ID | Other tasks can depend on this |
| `⛔ abcd1234` | Depends on | This task is blocked until the referenced task is done |

### Recurrence

`🔁 every week` / `🔁 every month` / `🔁 every day`

---

## Complete Task Line Format

```markdown
- [ ] #task SF-012 Fix timezone handling in shipping label generation [project:: ShipFast] [category:: bug] [severity:: critical] 🔺 ➕ 2026-03-13 🛫 2026-03-14 📅 2026-05-08
  - **Context:** Brief description of why this matters and where to look.
  - **Refs:** [[wikilink-to-related-note]] | [external link](https://...)
```

### Emoji Order Convention

priority → recurrence → created → start → scheduled → due

### Field Placement

| Field | Where | Why |
|---|---|---|
| Priority | Tasks emoji (`🔺` `⏫` `🔼` `🔽`) | Queryable by Tasks plugin |
| Due/Start/Scheduled | Tasks emoji (`📅` `🛫` `⏳`) | Queryable by both Tasks and Dataview |
| Created date | Tasks emoji (`➕`) | Auto-tracked |
| Project | Dataview inline field `[project:: X]` | Cross-project Dataview queries |
| Category | Dataview inline field `[category:: bug]` | Filterable in Dataview |
| Severity | Dataview inline field `[severity:: critical]` | Impact vs priority distinction |
| Short ID | Description text (`SF-012`) | Human-readable, searchable |
| `#task` | On the task line | Tasks plugin global filter |
| Context | Sub-bullet | Enough for a fresh session to act on |
| References | Sub-bullet | Wikilinks + external URLs |

---

## Dataview Inline Fields

```markdown
[project:: ShipFast] [category:: bug] [severity:: critical]
```

Valid categories: `bug` | `tech-debt` | `feature` | `refactor` | `performance` | `security` | `docs`

Valid severities: `critical` | `high` | `medium` | `low`

---

## Tasks Query Block (Tasks Plugin)

````markdown
```tasks
not done
path includes Projects/ShipFast
sort by priority
sort by due
short mode
```
````

## Dataview Query Block

````markdown
```dataview
TASK
FROM "Projects/ShipFast"
WHERE !completed AND category = "bug"
SORT due ASC
```
````

### When to Use Which

| Use Case | Tool |
|---|---|
| Task dashboard (due dates, priorities) | Tasks plugin |
| Cross-reference tasks with other notes | Dataview |
| MOC pages | Dataview |
| Task aggregations / statistics | DataviewJS |
| Recurring tasks | Tasks plugin |
| Task dependencies | Tasks plugin |

---

## Task Rules

- Due date default: 8 weeks from creation (adjustable)
- Never delete tasks — mark done (`[x]` + `✅`) or cancelled (`[-]` + `❌`)
- Short ID format: `{PROJECT_PREFIX}-{NNN}` (e.g., `SF-012`)
- Project prefix: first letters of project name, 2-3 chars
- `#task` tag is required on every task line (Tasks plugin global filter)

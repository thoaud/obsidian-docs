# Frontmatter Schemas

YAML frontmatter schemas for each note type in the CodeDocs vault. Fields marked **(required)** must always be set. All dates use `YYYY-MM-DD` format.

---

## Learning

```yaml
type: learning          # (required) always "learning"
date: YYYY-MM-DD        # (required) date created
language: TypeScript     # (required) primary language
framework: Next.js       # (optional) framework, omit if General
severity: high           # (required) critical | high | medium | low
tags: [tag1, tag2]       # (required) specific, searchable tags
context: ""              # (optional) what project/task triggered this
related: []              # (optional) wikilinks to related notes
```

## Task List

```yaml
type: task-list          # (required) always "task-list"
project: ShipFast        # (required) project name
```

## Decision (ADR)

```yaml
type: decision           # (required) always "decision"
date: YYYY-MM-DD         # (required) date created
project: ShipFast        # (required) project name
status: accepted         # (required) proposed | accepted | superseded | deprecated
tags: [tag1, tag2]       # (required) stack + concern tags
superseded_by: ""        # (optional) wikilink to superseding ADR
supersedes: ""           # (optional) wikilink to superseded ADR
```

## Research

```yaml
type: research           # (required) always "research"
date: YYYY-MM-DD         # (required) date created
project: ShipFast        # (required) project name
status: active           # (required) active | stale | archived
tags: [tag1, tag2]       # (required) topic tags
sources: []              # (optional) URLs or references
related: []              # (optional) wikilinks to related decisions/tasks
```

## Environment

```yaml
type: environment        # (required) always "environment"
date: YYYY-MM-DD         # (required) date created
stack: Laravel            # (required) primary stack/tool
os: macOS                # (optional) operating system if relevant
versions:                # (optional) specific version constraints
  php: "8.2"
  laravel: "11.x"
tags: [tag1, tag2]       # (required) specific tags
severity: high           # (required) critical | high | medium | low
related: []              # (optional) wikilinks
```

## Session Handoff

```yaml
type: session-handoff    # (required) always "session-handoff"
date: YYYY-MM-DD         # (required) session date
project: ShipFast        # (required) project name
tags: [tag1, tag2]       # (optional) topics covered
tasks_completed: []      # (optional) task IDs completed this session
tasks_created: []        # (optional) task IDs created this session
learnings_created: []    # (optional) wikilinks to learnings from this session
decisions_made: []       # (optional) wikilinks to decisions from this session
```

## Pattern

```yaml
type: pattern            # (required) always "pattern"
date: YYYY-MM-DD         # (required) date created
language: TypeScript     # (required) primary language
framework: Next.js       # (optional) framework, omit if General
tags: [tag1, tag2]       # (required) use-case tags
related: []              # (optional) wikilinks
```

## Glossary (Project)

```yaml
type: glossary           # (required) always "glossary"
project: ShipFast        # (required) project name
```

## Glossary Entry (Shared)

```yaml
type: glossary-entry     # (required) always "glossary-entry"
domain: ecommerce        # (required) domain category
tags: [tag1, tag2]       # (optional) related tags
```

## MOC (Map of Content)

```yaml
type: moc                # (required) always "moc"
```

## Dashboard

```yaml
type: dashboard          # (required) always "dashboard"
project: ShipFast        # (required for project dashboards) project name
```

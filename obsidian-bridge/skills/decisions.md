# Architecture Decision Records Skill

You are capturing an architectural decision. The router has already detected the project and stack.

## When This Triggers

- The AI makes or recommends an architectural choice
- The user says "decided to", "going with", "chose X over Y"
- An explicit ADR is requested
- A significant technology, library, or approach selection is made

## Step 1: Determine the Next ADR Number

List existing decision files to find the next sequential number:

```bash
obsidian files vault=CodeDocs folder="Projects/{ProjectName}/decisions"
```

Parse filenames (format: `NNN-slug.md`) and increment. If no decisions exist, start at `001`.

## Step 2: Create the Slug

Generate a descriptive kebab-case slug: `postgres-over-sqlite`, `railway-for-deployment`, `nextjs-over-remix`.

The slug should capture the decision, not just the topic. "database" is bad; "postgres-over-sqlite" is good.

## Step 3: Create the ADR

```bash
obsidian create vault=CodeDocs path="Projects/{ProjectName}/decisions/{NNN}-{slug}.md" content="---\ntype: decision\ndate: {today}\nproject: {ProjectName}\nstatus: {status}\ntags: [{stack_tags}, {concern_tags}]\nsuperseded_by:\nsupersedes:\n---\n\n# {NNN}. {Title}\n\n## Status\n\n**{Status}** — {brief status note}.\n\n## Context\n\n{what situation motivates this decision}\n\n## Decision\n\n{what change is being made}\n\n## Alternatives Considered\n\n### {Alternative 1}\n\n{description and trade-offs}\n\n### {Alternative 2}\n\n{description and trade-offs}\n\n## Consequences\n\n### Positive\n\n- {benefit 1}\n- {benefit 2}\n\n### Negative\n\n- {trade-off 1}\n\n### Risks\n\n- {risk 1}\n\n## Related\n\n- [[relevant links]]"
```

### Status Values

| Status | When |
|---|---|
| `proposed` | Decision is being considered, not yet accepted |
| `accepted` | Decision is final and in effect |
| `superseded` | Replaced by a newer decision |
| `deprecated` | No longer relevant, not replaced |

Default to `accepted` unless the user explicitly proposes without deciding.

### Tag Guidelines

Include both stack-level and concern-level tags for cross-project searchability:
- Stack tags: `#typescript/next-js`, `#php/laravel`
- Concern tags: `#deployment`, `#database`, `#authentication`, `#architecture`

## Step 4: Handle Superseding

If this decision supersedes an existing one:

```bash
# Update old ADR status
obsidian property:set vault=CodeDocs path="Projects/{ProjectName}/decisions/{old_NNN}-{old_slug}.md" name="status" value="superseded" type=text

# Set superseded_by link on old ADR
obsidian property:set vault=CodeDocs path="Projects/{ProjectName}/decisions/{old_NNN}-{old_slug}.md" name="superseded_by" value="[[Projects/{ProjectName}/decisions/{NNN}-{slug}]]" type=text

# Set supersedes link on new ADR
obsidian property:set vault=CodeDocs path="Projects/{ProjectName}/decisions/{NNN}-{slug}.md" name="supersedes" value="[[Projects/{ProjectName}/decisions/{old_NNN}-{old_slug}]]" type=text
```

## Step 5: Confirm

```
Created ADR {NNN}: {title} (status: {status}) in Projects/{ProjectName}/decisions/
Tags: {tags}
{If superseding: "Supersedes ADR {old_NNN}: {old_title}"}
```

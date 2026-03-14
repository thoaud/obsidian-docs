# /obs review — Vault Audit

Audit the vault for stale, overdue, or outdated content across all projects.

## Step 1: Find Overdue Tasks (All Projects)

```bash
obsidian tasks vault=CodeDocs todo format=json
```

Parse all open tasks and filter for those with `📅` dates before today. Group by project.

## Step 2: Find Stale Proposed Decisions

```bash
obsidian search:context vault=CodeDocs query="status: proposed" path="Projects" format=json
```

For each match, check the `date` frontmatter. If >4 weeks old, flag as stale.

```bash
obsidian properties vault=CodeDocs path="{decision_path}" format=yaml
```

## Step 3: Find Old Environment Notes

```bash
obsidian files vault=CodeDocs folder="Knowledge/Environment"
```

For each note, read the `date` property. If >6 months old, flag for review.

```bash
obsidian properties vault=CodeDocs path="{env_note_path}" format=yaml
```

## Step 4: Cross-Project Pattern Detection

Search for recurring learnings across projects:

```bash
obsidian search vault=CodeDocs query="type: learning" path="Knowledge/Learnings" format=json
```

Look for:
- Multiple learnings with similar tags across different dates → potential consolidation
- Learnings referencing the same framework version that may be outdated
- Similar titles suggesting duplicate or overlapping content

## Step 5: Stale Knowledge Detection

Check if learnings or environment notes reference outdated framework versions:
- Read the `versions` frontmatter on environment notes
- Compare with current known versions (from the project's manifest if available)
- Flag notes that reference versions >2 major versions behind

## Step 6: Stale Research Notes

```bash
obsidian search:context vault=CodeDocs query="status: active" path="Projects" format=json
```

Research notes with `status: active` and `date` >3 months old should be reviewed for staleness.

## Step 7: Format Output

```
🔍 Vault Review
━━━━━━━━━━━━━━━

## Overdue Tasks ({N} total)
{ProjectName}:
  - {ID} {title} (📅 {date} — {N} days overdue)
  - ...

{AnotherProject}:
  - ...

## Stale Decisions ({N} total)
  - {ProjectName}/decisions/{NNN}-{slug} — proposed {date} ({N} weeks ago)
  - ...

## Old Environment Notes ({N} total)
  - Knowledge/Environment/{Stack}/{slug} — {date} ({N} months old)
  - ...

## Potentially Stale Research ({N} total)
  - {ProjectName}/research/{slug} — active since {date} ({N} months ago)
  - ...

## Consolidation Opportunities
  - {N} learnings about "{topic}" across {N} dates — consider consolidating
  - ...

{If nothing found: "✅ Vault is clean — no overdue tasks, stale decisions, or outdated content."}
```

## Actions

After presenting the review, ask the user if they want to:
1. Mark stale decisions as `deprecated`
2. Archive old research notes (`status: archived`)
3. Update or remove outdated environment notes
4. Consolidate duplicate learnings

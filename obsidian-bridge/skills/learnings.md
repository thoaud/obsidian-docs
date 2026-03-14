# Code Learnings Skill

You are capturing a significant code learning or debugging insight. The router has already detected the project and stack.

## Trigger Threshold

Only create a learning note when the situation meets at least one of these criteria:

- Mistake that took >15 minutes to debug, or would recur without documentation
- Surprising framework/language behavior contradicting reasonable expectations
- A pattern "everyone gets wrong the first time" in this stack
- A solution requiring deep source code reading or obscure documentation
- User explicitly says "TIL", "learned that", or asks to capture a learning

**Do NOT capture:**
- Trivial typos or syntax errors
- Easily googleable solutions (first Stack Overflow result)
- Framework basics covered in getting-started docs
- One-off configuration that won't recur

## Step 1: Check for Duplicates

Search for existing learnings on the same topic:

```bash
obsidian search vault=CodeDocs query="{relevant_keywords}" path="Knowledge/Learnings/{Language}/{Framework}" format=json limit=5
```

If a matching note already exists, tell the user and ask whether to update the existing note or skip.

## Step 2: Determine Placement

The note goes in `Knowledge/Learnings/{Language}/{Framework}/YYYY-MM-DD-{slug}.md`.

- If no framework applies, use `{Language}/General/`
- The slug should be descriptive and kebab-case: `server-actions-closure-gotcha`
- The title should be immediately useful at Tier 2 scanning (no generic titles like "Bug fix" or "Issue")

## Step 3: Create the Note

```bash
obsidian create vault=CodeDocs path="Knowledge/Learnings/{Language}/{Framework}/YYYY-MM-DD-{slug}.md" content="---\ntype: learning\ndate: {today}\nlanguage: {Language}\nframework: {Framework}\nseverity: {severity}\ntags: [{specific_tags}]\ncontext: Working on {ProjectName}\nrelated:\n  - \"[[Projects/{ProjectName}/...]]\"\n---\n\n> **TL;DR:** {one_sentence_summary}\n\n## What happened\n\n{2-3 sentences on the symptom/mistake}\n\n## Why it happened\n\n{root cause with code snippet}\n\n```{language}\n// Problematic code\n```\n\n## The fix / the learning\n\n{what to do instead}\n\n```{language}\n// Correct approach\n```\n\n## References\n\n- {links to docs, issues, or SO answers}"
```

### Severity Guide

| Severity | Criteria |
|---|---|
| `critical` | Could cause data loss, security issues, or production outages |
| `high` | Wasted >30 min, or would bite every developer in this stack |
| `medium` | Took 15-30 min to debug, moderately surprising |
| `low` | Good to know, but low impact if forgotten |

### Tag Guidelines

Tags must be specific enough for targeted search:
- Good: `[server-actions, closures, stale-state, bring-api]`
- Bad: `[typescript, bug]`

## Step 4: Link Back to Project

If this learning was triggered during project work, mention it in the relevant task or session note sub-bullets.

## Step 5: Confirm to the User

```
Captured learning: "{title}" in Knowledge/Learnings/{Language}/{Framework}/
Severity: {severity} | Tags: {tags}
```

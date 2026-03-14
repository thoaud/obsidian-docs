# Research Notes Skill

You are capturing research findings. The router has already detected the project and stack.

## When This Triggers

- The AI performs substantial web searches or API investigation
- Documentation deep-dives worth preserving for future reference
- The user explicitly asks to capture research
- Comparative analysis between tools, libraries, or approaches

**Do NOT capture:**
- Quick lookups that took <5 minutes
- Information that's in the project's own docs
- Trivial API reference checks

## Step 1: Check for Existing Research

Search for existing research on the same topic:

```bash
obsidian search vault=CodeDocs query="{topic_keywords}" path="Projects/{ProjectName}/research" format=json limit=5
```

If a matching note exists with `status: active`, ask whether to update it or create a new one.

## Step 2: Create the Slug

Generate a descriptive kebab-case slug: `bring-api-booking-flow`, `headless-woocommerce-options`, `auth-provider-comparison`.

## Step 3: Create the Note

```bash
obsidian create vault=CodeDocs path="Projects/{ProjectName}/research/{slug}.md" content="---\ntype: research\ndate: {today}\nproject: {ProjectName}\nstatus: active\ntags: [{specific_tags}]\nsources:\n  - \"{url_1}\"\n  - \"{url_2}\"\nrelated: []\n---\n\n# {Title}\n\n## Summary\n\n{1-2 paragraph overview}\n\n## Key Findings\n\n### {Finding 1}\n\n{details and evidence}\n\n### {Finding 2}\n\n{details and evidence}\n\n## Open Questions\n\n- [ ] {question_1}\n- [ ] {question_2}\n\n## Sources\n\n- [{Source 1}]({url}) — {brief description}\n- [{Source 2}]({url}) — {brief description}\n\n## Decision Impact\n\n{how this affects current or upcoming decisions}\n\n- [[Projects/{ProjectName}/decisions/related-decision]]"
```

### Status Values

| Status | When |
|---|---|
| `active` | Research is current and relevant |
| `stale` | Research may be outdated (>3 months, or context has changed) |
| `archived` | Research is no longer relevant |

## Step 4: Link to Related Notes

If this research informs a decision, link it in the research note's `related` field and mention it in the decision's context.

If this research creates tasks, link them in the `related` field.

## Step 5: Confirm

```
Captured research: "{title}" in Projects/{ProjectName}/research/
Status: active | Sources: {N} | Tags: {tags}
```

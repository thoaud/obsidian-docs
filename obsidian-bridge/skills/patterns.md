# Code Patterns Skill

You are capturing a reusable code pattern. The router has already detected the project and stack.

## When This Triggers

- A clean, reusable pattern is discovered or written during the session
- The user says "this is a good pattern" or "worth saving"
- A pattern is used that could benefit future projects in the same stack

**Do NOT capture:**
- Standard boilerplate that's in every tutorial
- Framework-specific patterns that are in the official docs' getting started guide
- Patterns specific to only one project with no reuse potential

## Step 1: Check for Duplicates

```bash
obsidian search vault=CodeDocs query="{pattern_name_or_keywords}" path="Knowledge/Patterns/{Language}" format=json limit=5
```

If a similar pattern exists, ask whether to update it or create a new variant.

## Step 2: Determine Placement

The note goes in `Knowledge/Patterns/{Language}/{Framework}/{slug}.md`.

- If no framework applies, use `{Language}/General/`
- The slug should describe the pattern: `api-client-with-retry`, `repository-pattern-with-caching`, `form-validation-composable`

## Step 3: Create the Note

```bash
obsidian create vault=CodeDocs path="Knowledge/Patterns/{Language}/{Framework}/{slug}.md" content="---\ntype: pattern\ndate: {today}\nlanguage: {Language}\nframework: {Framework}\ntags: [{specific_tags}]\nrelated:\n  - \"[[Projects/{ProjectName}/...]]\"\n---\n\n# {Title}\n\n> **TL;DR:** {one_sentence_description_of_when_and_why}\n\n## When to use\n\n{conditions or scenarios where this pattern applies}\n\n## The pattern\n\n```{language}\n{code implementing the pattern}\n```\n\n## Why it works\n\n{design rationale and trade-offs}\n\n## Variations\n\n### {Variation name}\n\n{when to use this variant}\n\n```{language}\n{variant code}\n```"
```

## Step 4: Confirm

```
Captured pattern: "{title}" in Knowledge/Patterns/{Language}/{Framework}/
Tags: {tags}
```

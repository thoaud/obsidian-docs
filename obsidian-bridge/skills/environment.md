# Environment & Dependency Gotchas Skill

You are capturing an environment setup issue or dependency gotcha. The router has already detected the project and stack.

## When This Triggers

- Tricky environment setup that took significant time
- Version pinning requirements or dependency conflicts
- Platform-specific behavior (macOS vs Linux, etc.)
- Tool configuration that isn't obvious from documentation

## Step 1: Check for Duplicates

```bash
obsidian search vault=CodeDocs query="{tool_or_issue}" path="Knowledge/Environment" format=json limit=5
```

If a matching note exists, ask whether to update it or create a new one.

## Step 2: Determine Placement

The note goes in `Knowledge/Environment/{Stack}/{slug}.md`.

Stack is the primary tool/framework: `Laravel`, `Node`, `macOS`, `Docker`, `Python`, etc.

The slug should describe the specific issue: `servbay-php82-requirement`, `node20-fetch-timeout-default`, `docker-compose-m1-memory`.

## Step 3: Create the Note

```bash
obsidian create vault=CodeDocs path="Knowledge/Environment/{Stack}/{slug}.md" content="---\ntype: environment\ndate: {today}\nstack: {Stack}\nos: {os_if_relevant}\nversions:\n  {tool}: \"{version}\"\ntags: [{specific_tags}]\nseverity: {severity}\nrelated:\n  - \"[[Projects/{ProjectName}/...]]\"\n---\n\n# {Title}\n\n> **TL;DR:** {one_sentence_summary}\n\n## Problem\n\n{what went wrong or was unexpectedly required}\n\n## Solution\n\n{step-by-step fix}\n\n```bash\n# Commands or configuration\n```\n\n## Why\n\n{root cause — why this happens and why the fix works}\n\n## Versions\n\n| Tool | Version | Notes |\n|---|---|---|\n| {tool} | {version} | {notes} |"
```

## Step 4: Confirm

```
Captured environment note: "{title}" in Knowledge/Environment/{Stack}/
Severity: {severity} | Tags: {tags}
```

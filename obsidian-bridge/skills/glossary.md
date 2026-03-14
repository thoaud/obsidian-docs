# Glossary Skill

You are managing glossary terms. The router has already detected the project.

## When This Triggers

- New domain-specific terminology is encountered
- The user asks "what does X mean" in a project context
- Abbreviations or acronyms need defining
- Project-specific conventions need documenting

## Dual-Layer Glossary

There are two glossary levels:

1. **Project glossary:** `Projects/{ProjectName}/glossary.md` — terms specific to this project
2. **Shared glossary:** `Glossary/{domain}.md` — domain terms that span projects (e.g., ecommerce, shipping)

## Step 1: Check Both Layers

Before adding a term, check if it already exists:

```bash
# Check project glossary
obsidian search vault=CodeDocs query="{term}" path="Projects/{ProjectName}/glossary.md" format=json

# Check shared glossary
obsidian search vault=CodeDocs query="{term}" path="Glossary" format=json
```

If the term exists, tell the user and ask whether to update the existing definition.

## Step 2: Determine Placement

- If the term is specific to this project only → project glossary
- If the term is a domain concept used across projects → shared glossary
- If unsure, default to project glossary (can be promoted to shared later)

## Step 3A: Add to Project Glossary

Read the existing glossary to insert alphabetically:

```bash
obsidian read vault=CodeDocs path="Projects/{ProjectName}/glossary.md"
```

Append the new term:

```bash
obsidian append vault=CodeDocs path="Projects/{ProjectName}/glossary.md" content="\n### {Term}\n\n**Definition:** {clear, concise definition}\n\n**Usage:** {how this term is used in {ProjectName}}\n\n**Related:** [[relevant links]]"
```

## Step 3B: Add to Shared Glossary

Check if the domain file exists:

```bash
obsidian files vault=CodeDocs folder="Glossary"
```

If the domain file exists, read it and append. If not, create it:

```bash
obsidian create vault=CodeDocs path="Glossary/{domain}.md" content="---\ntype: glossary-entry\ndomain: {domain}\ntags: [{domain_tags}]\n---\n\n# {Domain} Glossary\n\n### {Term}\n\n**Definition:** {definition}\n\n**Usage:** {general usage context}"
```

## Step 3C: Cross-Reference

When a project term has a shared definition, link to it:

```markdown
**{Term}** — See [[Glossary/{domain}#{Term}]] for the general definition. In {ProjectName} specifically, {project-specific usage}.
```

## Step 4: Confirm

```
Added glossary term: "{Term}" to {location}
Definition: {brief definition}
```

# Linking Conventions

## Link Types

- **Internal links:** Use `[[wikilink]]` format for all links within the vault
- **External links:** Use standard markdown `[text](url)` for external URLs
- **Heading links:** Use `[[note#heading]]` to link to a specific section

## Cross-Linking Rules

### Knowledge ↔ Projects

- Learnings link back to the project that triggered them via `related` frontmatter field
- Tasks and decisions link to relevant learnings/patterns via sub-bullet `**Refs:**` lines
- Environment notes link to projects where the issue was encountered

### Within Projects

- Decisions link to research notes that informed them
- Tasks link to decisions that created them
- Session handoffs link to everything touched during the session
- Dashboard aggregates via query blocks (no manual links needed)

### Within Knowledge

- Patterns can reference learnings that motivated them
- Environment notes can reference related patterns or learnings
- MOC `_index.md` files use Dataview queries (no manual links)

## Tag Conventions

| Tag | Usage |
|---|---|
| `#task` | Required on every task line (Tasks plugin global filter) |
| `#decision` | On ADR notes |
| `#language/framework` | On Knowledge notes (e.g., `#typescript/next-js`) |
| `#domain/topic` | Domain-specific tags (e.g., `#shipping/bring-api`) |

### Tag Rules

- Use lowercase, hyphenated tags: `#next-js` not `#NextJS`
- Use nested tags for hierarchy: `#typescript/next-js`, `#php/laravel`
- Stack-level tags on decisions enable cross-project search
- Be specific: `#server-actions` is better than `#typescript` for searchability

## Frontmatter `related` Field

Use a YAML list of wikilinks:

```yaml
related:
  - "[[Projects/ShipFast/decisions/001-postgres-over-sqlite]]"
  - "[[Knowledge/Learnings/TypeScript/Next.js/2026-03-13-server-actions-gotcha]]"
```

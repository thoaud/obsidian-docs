# Obsidian CLI — Command Reference

All commands target the CodeDocs vault: `obsidian <command> vault=CodeDocs [options]`

> **Note:** File paths use forward slashes. Quote values with spaces. Use `\n` for newlines in content values.

---

## File Operations

| Operation | Command | Notes |
|---|---|---|
| Create | `obsidian create vault=CodeDocs path="..." content="..."` | Supports `template=<name>`, `overwrite` |
| Create from template | `obsidian create vault=CodeDocs path="..." template="<name>"` | Uses vault's Templates/ folder |
| Read | `obsidian read vault=CodeDocs path="..."` | Full file contents |
| Append | `obsidian append vault=CodeDocs path="..." content="..."` | Adds to end of file |
| Prepend | `obsidian prepend vault=CodeDocs path="..." content="..."` | Adds to start of file |
| Delete | `obsidian delete vault=CodeDocs path="..." permanent` | `permanent` skips trash |
| Move/rename | `obsidian move vault=CodeDocs path="..." to="..."` | Auto-updates wikilinks |

## Task Operations

| Operation | Command | Notes |
|---|---|---|
| All open tasks | `obsidian tasks vault=CodeDocs todo format=json` | Vault-wide |
| Project tasks | `obsidian tasks vault=CodeDocs path="Projects/{name}" todo format=json` | Scoped |
| Done tasks | `obsidian tasks vault=CodeDocs done format=json` | Completed |
| Verbose (grouped) | `obsidian tasks vault=CodeDocs todo verbose` | Groups by file with line numbers |
| Toggle task | `obsidian task vault=CodeDocs path="..." line=N toggle` | Toggles checkbox |
| Mark done | `obsidian task vault=CodeDocs path="..." line=N done` | Sets `[x]` |
| Count tasks | `obsidian tasks vault=CodeDocs todo total` | Count only |

## Frontmatter / Property Operations

| Operation | Command | Notes |
|---|---|---|
| Set property | `obsidian property:set vault=CodeDocs path="..." name="key" value="val" type=text` | Types: text, list, number, checkbox, date, datetime |
| Read property | `obsidian property:read vault=CodeDocs path="..." name="key"` | Returns value |
| Remove property | `obsidian property:remove vault=CodeDocs path="..." name="key"` | Removes from frontmatter |
| List properties | `obsidian properties vault=CodeDocs path="..." format=yaml` | All properties on a file |

## Search Operations

| Operation | Command | Notes |
|---|---|---|
| Search vault | `obsidian search vault=CodeDocs query="..." format=json` | Text search |
| Search in folder | `obsidian search vault=CodeDocs query="..." path="..." format=json` | Scoped |
| Search with context | `obsidian search:context vault=CodeDocs query="..." format=json` | Returns matching lines |
| Count matches | `obsidian search vault=CodeDocs query="..." total` | Count only |

## Folder & File Listing

| Operation | Command | Notes |
|---|---|---|
| List folders | `obsidian folders vault=CodeDocs folder="..."` | Lists subfolders |
| Check folder exists | `obsidian folder vault=CodeDocs path="..."` | Returns folder info |
| List files | `obsidian files vault=CodeDocs folder="..."` | Lists files in folder |
| Count files | `obsidian files vault=CodeDocs folder="..." total` | Count only |

## Tag Operations

| Operation | Command | Notes |
|---|---|---|
| All tags | `obsidian tags vault=CodeDocs counts sort=count` | Vault-wide overview |
| Tag info | `obsidian tag vault=CodeDocs name="#tag" verbose` | Files using the tag |
| File tags | `obsidian tags vault=CodeDocs path="..." format=json` | Tags for specific file |

## Template Operations

| Operation | Command | Notes |
|---|---|---|
| List templates | `obsidian templates vault=CodeDocs` | Available templates |
| Read template | `obsidian template:read vault=CodeDocs name="..." resolve title="..."` | Resolves `{{date}}`, `{{title}}` |

## Backlinks

| Operation | Command | Notes |
|---|---|---|
| List backlinks | `obsidian backlinks vault=CodeDocs path="..." format=json` | What links to this file |
| Count backlinks | `obsidian backlinks vault=CodeDocs path="..." total` | Count only |

---

## Shell Escaping Notes

- Emoji characters work directly in `content="..."` values
- For multi-line content, use `\n` within the quoted string
- YAML frontmatter in content: escape inner quotes or use single quotes inside double quotes
- Wikilinks `[[...]]` need no special escaping inside quoted content
- Dataview inline fields `[key:: value]` work directly in content strings

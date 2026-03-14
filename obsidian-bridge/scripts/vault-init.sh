#!/bin/bash
# vault-init.sh — Bootstrap the CodeDocs vault structure
# Usage: ./vault-init.sh [vault_name]

VAULT="${1:-CodeDocs}"

echo "Initializing vault: $VAULT"

# Create top-level placeholder files to establish directories
for dir in "Projects" "Knowledge/Learnings" "Knowledge/Patterns" "Knowledge/Environment" "Glossary" "General"; do
  obsidian create vault="$VAULT" path="$dir/.gitkeep" content=" " 2>/dev/null
  echo "  Created $dir/"
done

# Create Knowledge MOC index files
obsidian create vault="$VAULT" path="Knowledge/Learnings/_index.md" content="---
type: moc
---

# Learnings

\`\`\`dataview
TABLE language, framework, severity, date
FROM \"Knowledge/Learnings\"
WHERE type = \"learning\"
SORT date DESC
\`\`\`" 2>/dev/null
echo "  Created Knowledge/Learnings/_index.md"

obsidian create vault="$VAULT" path="Knowledge/Patterns/_index.md" content="---
type: moc
---

# Patterns

\`\`\`dataview
TABLE language, framework, date
FROM \"Knowledge/Patterns\"
WHERE type = \"pattern\"
SORT date DESC
\`\`\`" 2>/dev/null
echo "  Created Knowledge/Patterns/_index.md"

obsidian create vault="$VAULT" path="Knowledge/Environment/_index.md" content="---
type: moc
---

# Environment Notes

\`\`\`dataview
TABLE stack, os, severity, date
FROM \"Knowledge/Environment\"
WHERE type = \"environment\"
SORT date DESC
\`\`\`" 2>/dev/null
echo "  Created Knowledge/Environment/_index.md"

# Create master dashboard
obsidian create vault="$VAULT" path="Projects/_dashboard.md" content="---
type: dashboard
---

# Projects — Master Dashboard

## All Open Tasks by Priority

\`\`\`tasks
not done
path includes Projects
sort by priority
sort by due
short mode
\`\`\`

## Overdue Tasks (All Projects)

\`\`\`tasks
not done
path includes Projects
due before today
sort by due
\`\`\`

## Recent Decisions (All Projects)

\`\`\`dataview
TABLE project, status, date
FROM \"Projects\"
WHERE type = \"decision\"
SORT date DESC
LIMIT 10
\`\`\`" 2>/dev/null
echo "  Created Projects/_dashboard.md"

# Create general tasks file
obsidian create vault="$VAULT" path="General/tasks.md" content="---
type: task-list
project: General
---

# General — Tasks

\`\`\`tasks
not done
path includes General
sort by priority
sort by due
short mode
\`\`\`" 2>/dev/null
echo "  Created General/tasks.md"

echo ""
echo "Vault '$VAULT' initialized successfully."
echo ""
echo "Next steps:"
echo "  1. Install templates by copying obsidian-bridge/templates/*.md into vault Templates/ folder"
echo "  2. Symlink the skill: ln -s /path/to/obsidian-bridge ~/.claude/skills/obsidian-bridge"

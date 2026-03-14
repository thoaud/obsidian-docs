#!/usr/bin/env bash
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "$0")/obsidian-bridge" && pwd)"
GLOBAL_SKILLS="$HOME/.claude/skills"

mkdir -p "$GLOBAL_SKILLS"

# Symlink the entire skill directory (idempotent)
ln -sfn "$SKILL_DIR" "$GLOBAL_SKILLS/obsidian-bridge"

echo "✓ Installed obsidian-bridge skill globally"
echo "  $GLOBAL_SKILLS/obsidian-bridge -> $SKILL_DIR"
echo "  Restart Claude Code for the change to take effect"

#!/usr/bin/env bash
# Installer for the /refine Claude Code skill.
# Copies the bundled skill into ~/.claude/skills/refine/

set -euo pipefail

# Resolve the directory this script lives in, so it works no matter where it's run from.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/refine"
DEST="$HOME/.claude/skills/refine"

if [ ! -f "$SRC/SKILL.md" ]; then
  echo "❌ Could not find refine/SKILL.md next to this script. Run install.sh from inside the refine-skill folder." >&2
  exit 1
fi

mkdir -p "$HOME/.claude/skills"

if [ -d "$DEST" ]; then
  echo "⚠️  $DEST already exists — overwriting."
  rm -rf "$DEST"
fi

cp -R "$SRC" "$DEST"

echo "✅ Installed /refine to $DEST"
echo "   Restart Claude Code (or start a new session), then try:  /refine fix this bug"

# Friendly heads-up about the clipboard dependency.
if ! command -v pbcopy >/dev/null 2>&1; then
  echo "ℹ️  Note: 'pbcopy' not found (you're probably not on macOS)."
  echo "    The skill still works — it'll just skip the auto clipboard copy."
fi

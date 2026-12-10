#!/usr/bin/env bash
# Copies every skill into ~/.claude/skills so Claude Code picks them up in all projects.
# Then connect the data: claude mcp add --transport http datadrew https://mcp.datadrew.io
set -euo pipefail
SRC="$(cd "$(dirname "$0")/skills" && pwd)"
DEST="$HOME/.claude/skills"
mkdir -p "$DEST"
for d in "$SRC"/*/; do
  name="$(basename "$d")"
  mkdir -p "$DEST/$name"
  cp -R "$d/." "$DEST/$name/"
  echo "installed $name"
done
echo
echo "Done. Next, connect your store and ad data (free, read-only):"
echo "  claude mcp add --transport http datadrew https://mcp.datadrew.io"
echo "Then restart Claude Code (or start a new session) to load the skills."

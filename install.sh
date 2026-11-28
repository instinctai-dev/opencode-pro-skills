#!/usr/bin/env sh
# Installs the skills and the working method for opencode (global).
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
mkdir -p "$DEST/skills"
cp -r "$DIR"/skills/* "$DEST/skills/"
if [ -f "$DEST/AGENTS.md" ]; then
  cp "$DEST/AGENTS.md" "$DEST/AGENTS.md.bak"
  echo "Existing AGENTS.md backed up to AGENTS.md.bak"
fi
cp "$DIR/AGENTS.md" "$DEST/AGENTS.md"
echo "Installed $(ls "$DIR/skills" | wc -l) skills to $DEST/skills"

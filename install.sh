#!/usr/bin/env bash
# Install/update Agentic Product Engineering commands + templates globally.
# Copies files from this repo into ~/.claude/.
# Stamps version hash for update detection.
#
# Usage: ./install.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"
TEMPLATES_DIR="$CLAUDE_DIR/templates"
VERSION_FILE="$CLAUDE_DIR/.agentic-pe-version"

# Version = hash of all source files
version_hash() {
  find "$REPO_DIR/commands" "$REPO_DIR/templates" "$REPO_DIR/start-product.md" \
    -name '*.md' -exec sha256sum {} + 2>/dev/null | sort | sha256sum | cut -d' ' -f1
}

CURRENT_HASH="$(version_hash)"

# Check if update needed
if [ -f "$VERSION_FILE" ]; then
  INSTALLED_HASH="$(cat "$VERSION_FILE")"
  if [ "$CURRENT_HASH" = "$INSTALLED_HASH" ]; then
    echo "Already up to date."
    exit 0
  fi
  echo "Update available. Installing..."
else
  echo "First install..."
fi

echo ""
echo "Source: $REPO_DIR"
echo "Target: $CLAUDE_DIR"
echo ""

mkdir -p "$COMMANDS_DIR"
mkdir -p "$TEMPLATES_DIR"

echo "Commands:"
for cmd in "$REPO_DIR/commands/"*.md; do
  name="$(basename "$cmd")"
  cp "$cmd" "$COMMANDS_DIR/$name"
  echo "  $name"
done

# start-product lives in repo root
cp "$REPO_DIR/start-product.md" "$COMMANDS_DIR/start-product.md"
echo "  start-product.md"

echo ""
echo "Templates:"
for tmpl in "$REPO_DIR/templates/"*.md; do
  name="$(basename "$tmpl")"
  cp "$tmpl" "$TEMPLATES_DIR/$name"
  echo "  $name"
done

# Stamp version
echo "$CURRENT_HASH" > "$VERSION_FILE"

echo ""
echo "Done. Version: ${CURRENT_HASH:0:12}"

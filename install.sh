#!/usr/bin/env bash
# Install/update Agentic Product Engineering for the current user.
#
# The repo is the source of truth. This script copies:
#   commands/*.md + start-product.md  -> ~/.claude/commands/          (slash commands)
#   templates/*.md                    -> ~/.local/share/agentic-workflow/templates/
#   project/*.md                      -> ~/.local/share/agentic-workflow/project/  (copied into new projects)
#   project/dev-workflow.md           -> ~/.claude/dev-workflow.md   (global default for all projects)
# Installed copies are overwritten on every update: edit the repo, not the copies.
#
# Usage: ./install.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
COMMANDS_DIR="$HOME/.claude/commands"
DATA_DIR="$HOME/.local/share/agentic-workflow"
VERSION_FILE="$DATA_DIR/VERSION"

# Legacy locations from earlier versions (removed on install).
LEGACY_TEMPLATES_DIR="$HOME/.claude/templates"
LEGACY_VERSION_FILE="$HOME/.claude/.agentic-pe-version"

# Version = hash of all installed source files.
version_hash() {
  find "$REPO_DIR/commands" "$REPO_DIR/templates" "$REPO_DIR/project" \
    "$REPO_DIR/start-product.md" "$REPO_DIR/standards.md" -type f -name '*.md' \
    -exec sha256sum {} + | sed "s|$REPO_DIR/||" | sort | sha256sum | cut -d' ' -f1
}

mkdir -p "$DATA_DIR"
# Always record where the repo lives, so /update-workflow finds it on any machine.
echo "$REPO_DIR" > "$DATA_DIR/REPO"

CURRENT_HASH="$(version_hash)"

if [ -f "$VERSION_FILE" ]; then
  if [ "$CURRENT_HASH" = "$(cat "$VERSION_FILE")" ]; then
    echo "Already up to date."
    exit 0
  fi
  echo "Update available. Installing..."
else
  echo "First install..."
fi

echo ""
echo "Source: $REPO_DIR"
echo ""

mkdir -p "$COMMANDS_DIR" "$DATA_DIR/templates" "$DATA_DIR/project"

echo "Commands -> $COMMANDS_DIR"
for cmd in "$REPO_DIR/commands/"*.md "$REPO_DIR/start-product.md"; do
  cp "$cmd" "$COMMANDS_DIR/"
  echo "  $(basename "$cmd")"
done

echo ""
echo "Templates -> $DATA_DIR/templates"
for tmpl in "$REPO_DIR/templates/"*.md; do
  cp "$tmpl" "$DATA_DIR/templates/"
  echo "  $(basename "$tmpl")"
done

echo ""
echo "Project files -> $DATA_DIR/project"
cp "$REPO_DIR/project/"*.md "$REPO_DIR/standards.md" "$DATA_DIR/project/"
for f in "$REPO_DIR/project/"*.md "$REPO_DIR/standards.md"; do echo "  $(basename "$f")"; done

echo ""
echo "Global dev workflow -> $HOME/.claude/dev-workflow.md"
cp "$REPO_DIR/project/dev-workflow.md" "$HOME/.claude/dev-workflow.md"

# Migrate: remove the templates this repo used to install into ~/.claude/templates.
if [ -d "$LEGACY_TEMPLATES_DIR" ]; then
  for tmpl in "$REPO_DIR/templates/"*.md; do
    rm -f "$LEGACY_TEMPLATES_DIR/$(basename "$tmpl")"
  done
  rmdir "$LEGACY_TEMPLATES_DIR" 2>/dev/null && echo "" && echo "Removed legacy $LEGACY_TEMPLATES_DIR" || true
fi
rm -f "$LEGACY_VERSION_FILE"

echo "$CURRENT_HASH" > "$VERSION_FILE"

echo ""
echo "Done. Version: ${CURRENT_HASH:0:12}"

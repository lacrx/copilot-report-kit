#!/usr/bin/env bash
# Install the report kit for GitHub Copilot CLI.
#
#   ./install.sh              install or update
#   ./install.sh --uninstall  remove what this script added
#
# Skills and scripts are symlinked into this checkout, so `git pull` updates them.
# Existing files are never overwritten: the instructions block is fenced by markers
# and replaced in place, and the stylesheet and ste config are copied only if absent.
# Works with bash 3.2 (macOS) and later.
set -euo pipefail

KIT="$(cd "$(dirname "$0")" && pwd)"
COPILOT_DIR="${COPILOT_HOME:-$HOME/.copilot}"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
REPORTS_DIR="${REPORTS_DIR:-$HOME/reports}"
STE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ste"
INSTR="$COPILOT_DIR/copilot-instructions.md"
START="<!-- copilot-report-kit:start -->"
END="<!-- copilot-report-kit:end -->"

SKILLS="html-report concise-writing"
SCRIPTS="report-publish report-index report-chrome"

# Print the instructions file without the kit's block.
strip_block() {
  awk -v s="$START" -v e="$END" '$0==s{skip=1;next} $0==e{skip=0;next} !skip' "$1"
}

link() {
  # Refuse to replace a real file someone else put there.
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    echo "skip: $2 exists and is not a symlink" >&2
    return 0
  fi
  ln -sfn "$1" "$2"
  echo "link: $2"
}

unlink_ours() {
  if [ -L "$1" ] && case "$(readlink "$1")" in "$KIT"/*) true ;; *) false ;; esac; then
    rm "$1"
    echo "removed: $1"
  fi
}

if [ "${1:-}" = "--uninstall" ]; then
  for s in $SKILLS; do unlink_ours "$COPILOT_DIR/skills/$s"; done
  for b in $SCRIPTS; do unlink_ours "$BIN_DIR/$b"; done
  if [ -f "$INSTR" ] && grep -qF "$START" "$INSTR"; then
    tmp="$(mktemp)"
    strip_block "$INSTR" >"$tmp" && mv "$tmp" "$INSTR"
    echo "removed block: $INSTR"
  fi
  echo "Left in place: $REPORTS_DIR and $STE_DIR/config.json"
  exit 0
fi

mkdir -p "$COPILOT_DIR/skills" "$BIN_DIR" "$REPORTS_DIR" "$STE_DIR"

for s in $SKILLS; do link "$KIT/skills/$s" "$COPILOT_DIR/skills/$s"; done
for b in $SCRIPTS; do
  chmod +x "$KIT/bin/$b"
  link "$KIT/bin/$b" "$BIN_DIR/$b"
done

# The always-on rules, as a fenced block, so a re-run replaces it and leaves
# the rest of the file alone.
tmp="$(mktemp)"
if [ -f "$INSTR" ]; then strip_block "$INSTR" >"$tmp"; fi
{
  cat "$tmp"
  [ -s "$tmp" ] && echo
  echo "$START"
  cat "$KIT/config/copilot-instructions.md"
  echo "$END"
} >"$INSTR.new"
mv "$INSTR.new" "$INSTR"
rm -f "$tmp"
echo "updated: $INSTR"

if [ ! -e "$REPORTS_DIR/report.css" ]; then
  cp "$KIT/assets/report.css" "$REPORTS_DIR/report.css"
  echo "copied: $REPORTS_DIR/report.css"
fi
"$BIN_DIR/report-index" --dir "$REPORTS_DIR" >/dev/null

if [ ! -e "$STE_DIR/config.json" ]; then
  cp "$KIT/config/ste.json" "$STE_DIR/config.json"
  echo "copied: $STE_DIR/config.json"
fi

echo
command -v python3 >/dev/null || echo "missing: python3 (the report scripts need it)"
command -v ste-lint >/dev/null || echo "missing: ste-lint. Install with: npm install -g agent-ste"
case ":$PATH:" in *":$BIN_DIR:"*) ;; *) echo "note: add $BIN_DIR to PATH" ;; esac
echo "Done. Reports go to $REPORTS_DIR. Restart Copilot CLI to load the skills."

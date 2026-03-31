#!/bin/bash
# init.sh — Initialize project with SuperPM directory structure

set -e

CLAUDE_DIR=".claude"

echo ""
echo "  ____                        ____  __  __ "
echo " / ___| _   _ _ __   ___ _ __|  _ \\|  \\/  |"
echo " \\___ \\| | | | '_ \\ / _ \\ '__| |_) | |\\/| |"
echo "  ___) | |_| | |_) |  __/ |  |  __/| |  | |"
echo " |____/ \\__,_| .__/ \\___|_|  |_|   |_|  |_|"
echo "             |_|                             "
echo ""
echo "  Project Management for Claude Code"
echo ""
echo "========================================"
echo ""

# Check CLI tools
echo "--- Checking Tools ---"
echo ""

gh_ok=false
glab_ok=false

if command -v gh >/dev/null 2>&1; then
  echo "  [OK] gh CLI found"
  if gh auth status >/dev/null 2>&1; then
    echo "  [OK] gh authenticated"
    gh_ok=true
  else
    echo "  [WARN] gh not authenticated (run: gh auth login)"
  fi
else
  echo "  [--] gh CLI not found (optional, for GitHub integration)"
fi

if command -v glab >/dev/null 2>&1; then
  echo "  [OK] glab CLI found"
  if glab auth status >/dev/null 2>&1; then
    echo "  [OK] glab authenticated"
    glab_ok=true
  else
    echo "  [WARN] glab not authenticated (run: glab auth login)"
  fi
else
  echo "  [--] glab CLI not found (optional, for GitLab integration)"
fi

echo ""

# Create directory structure
echo "--- Creating Directory Structure ---"
echo ""

for dir in "$CLAUDE_DIR/prds" "$CLAUDE_DIR/epics" "$CLAUDE_DIR/sprints" "$CLAUDE_DIR/templates"; do
  if [ -d "$dir" ]; then
    echo "  [EXISTS] $dir"
  else
    mkdir -p "$dir"
    echo "  [CREATED] $dir"
  fi
done

echo ""

# Create GitHub labels if in a GitHub repo
if [ "$gh_ok" = true ] && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "--- Creating GitHub Labels ---"
  echo ""

  labels=(
    "P0:critical:d73a4a"
    "P1:high:e99695"
    "P2:medium:f9d0c4"
    "P3:low:fef2c0"
    "epic:epic tracking:0075ca"
    "risk:high:b60205"
    "size:XS:c2e0c6"
    "size:S:c2e0c6"
    "size:M:c2e0c6"
    "size:L:c2e0c6"
    "size:XL:c2e0c6"
  )

  for label_spec in "${labels[@]}"; do
    IFS=':' read -r label_name label_desc label_color <<< "$label_spec"
    if gh label create "$label_name" --description "$label_desc" --color "$label_color" 2>/dev/null; then
      echo "  [CREATED] Label: $label_name"
    else
      echo "  [EXISTS] Label: $label_name"
    fi
  done

  echo ""
fi

# Summary
echo "========================================"
echo "  Setup Complete!"
echo ""
echo "  Next steps:"
echo "    1. Create a PRD:   Write .claude/prds/<name>.md"
echo "    2. Create an epic: mkdir .claude/epics/<name>"
echo "    3. Add tasks:      Write .claude/epics/<name>/1.md"
echo "    4. Plan a sprint:  Write .claude/sprints/sprint-1.md"
echo "    5. Run status:     bash scripts/in-progress.sh"
echo ""
echo "  Run 'bash scripts/help.sh' for all commands."
echo "========================================"

exit 0

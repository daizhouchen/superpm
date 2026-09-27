#!/bin/bash
# Initialize local SuperPM records; remote labels require --labels.
set -e

create_labels=false
case "${1:-}" in
  "") ;;
  --labels) create_labels=true ;;
  -h|--help)
    echo "Usage: init.sh [--labels]"
    echo "Create local project directories. --labels also creates GitHub labels."
    exit 0 ;;
  *) echo "Unknown argument: $1" >&2; exit 2 ;;
esac
[ "$#" -le 1 ] || { echo "Usage: init.sh [--labels]" >&2; exit 2; }

CLAUDE_DIR=".claude"
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

if [ "$create_labels" = true ]; then
  command -v gh >/dev/null 2>&1 || { echo "gh CLI is required for --labels." >&2; exit 1; }
  remote_url=$(git remote get-url origin 2>/dev/null) || { echo "No origin remote found." >&2; exit 1; }
  case "$remote_url" in
    https://github.com/*|git@github.com:*|ssh://git@github.com/*) ;;
    *) echo "--labels requires a github.com origin; no labels created." >&2; exit 1 ;;
  esac
  # Explicit repository targeting avoids CLI defaults selecting another repository.
  existing_labels=$(gh label list --repo "$remote_url" --limit 1000 --json name --jq '.[].name') || exit 1
fi

echo "SuperPM — local project setup"
for dir in "$CLAUDE_DIR/prds" "$CLAUDE_DIR/epics" "$CLAUDE_DIR/sprints" "$CLAUDE_DIR/templates"; do
  mkdir -p "$dir"
  echo "  Ready: $dir"
done

if [ "$create_labels" = true ]; then
  labels=(
    "P0|critical|d73a4a"
    "P1|high|e99695"
    "P2|medium|f9d0c4"
    "P3|low|fef2c0"
    "epic|epic tracking|0075ca"
    "task|task tracking|1D76DB"
    "feature|feature tracking|0E8A16"
    "risk:high|high risk|b60205"
    "size:XS|extra small|c2e0c6"
    "size:S|small|c2e0c6"
    "size:M|medium|c2e0c6"
    "size:L|large|c2e0c6"
    "size:XL|extra large|c2e0c6"
  )
  for label_spec in "${labels[@]}"; do
    IFS='|' read -r label_name label_desc label_color <<< "$label_spec"
    if printf '%s\n' "$existing_labels" | grep -Fxq -- "$label_name"; then
      echo "  Existing label: $label_name"
    else
      gh label create "$label_name" --repo "$remote_url" --description "$label_desc" --color "$label_color"
      echo "  Created label: $label_name"
    fi
  done
fi

echo "Setup complete. Run reports from this project root:"
printf '  bash "%s/status.sh"\n' "$SCRIPT_DIR"
printf '  bash "%s/help.sh"\n' "$SCRIPT_DIR"

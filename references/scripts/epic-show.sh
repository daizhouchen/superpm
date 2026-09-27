#!/bin/bash
set -e

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

progress_bar() {
  local pct="${1%%%}"
  pct=${pct:-0}
  local width=20
  local filled=$((pct * width / 100))
  local empty=$((width - filled))
  local bar=""
  for ((i=0; i<filled; i++)); do bar="${bar}█"; done
  for ((i=0; i<empty; i++)); do bar="${bar}░"; done
  echo "[${bar}] ${pct}%"
}

status_icon() {
  case "$1" in
    open)         echo "[ ]" ;;
    in-progress)  echo "[>]" ;;
    review)       echo "[?]" ;;
    closed|done)  echo "[x]" ;;
    *)            echo "[ ]" ;;
  esac
}

if [ -z "$1" ]; then
  echo "Usage: epic-show.sh <epic-name>"
  exit 0
fi

epic_name="$1"
epic_dir=".claude/epics/${epic_name}"
epic_file="${epic_dir}/epic.md"

if [ ! -f "$epic_file" ]; then
  echo "Epic not found: $epic_name"
  echo ""
  echo "Available epics:"
  if [ -d ".claude/epics" ]; then
    for d in .claude/epics/*/; do
      [ -d "$d" ] || continue
      [[ "$d" == *"/archived/"* ]] && continue
      [ -f "${d}epic.md" ] || continue
      echo "  - $(basename "$d")"
    done
  fi
  exit 0
fi

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Epic: ${epic_name}"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Metadata
es=$(get_field "$epic_file" "status")
ep=$(get_field "$epic_file" "progress")
epr=$(get_field "$epic_file" "priority")
er=$(get_field "$epic_file" "risk")
eh=$(get_field "$epic_file" "estimated_hours")
ea=$(get_field "$epic_file" "actual_hours")
eg=$(get_field "$epic_file" "github")
esprint=$(get_field "$epic_file" "sprint")
eprd=$(get_field "$epic_file" "prd")

echo "── Metadata ─────────────────────────────────────────────────"
echo "    Status:     ${es:-unknown}"
echo "    Priority:   ${epr:-unset}"
echo "    Risk:       ${er:-unset}"
echo "    Sprint:     ${esprint:-N/A}"
echo "    PRD:        ${eprd:-N/A}"
echo "    GitHub:     ${eg:-N/A}"
echo "    Hours:      ${ea:-0}h / ${eh:-0}h estimated"
echo ""

# Progress bar
bar=$(progress_bar "$ep")
echo "── Progress ─────────────────────────────────────────────────"
echo "    $bar"
echo ""

# Task list
echo "── Tasks ──────────────────────────────────────────────────────"
task_count=0
next_actions=""
for task_file in "$epic_dir"/[0-9]*.md; do
  [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
  [ -f "$task_file" ] || continue
  task_count=$((task_count + 1))
  tn=$(get_field "$task_file" "name")
  ts=$(get_field "$task_file" "status")
  tp=$(get_field "$task_file" "priority")
  ta=$(get_field "$task_file" "assignee")
  task_num=$(basename "$task_file" .md)
  icon=$(status_icon "$ts")
  assignee_str=""
  if [ -n "$ta" ] && [ "$ta" != '""' ] && [ "$ta" != "''" ]; then
    assignee_str=" -> ${ta}"
  fi
  printf "    %s #%-4s [%-2s] %-30s (%s)%s\n" "$icon" "$task_num" "$tp" "$tn" "$ts" "$assignee_str"

  # Collect next actions (open tasks)
  if [ "$ts" = "open" ]; then
    next_actions="${next_actions}    -> #${task_num} ${tn} [${tp}]\n"
  fi
done

if [ "$task_count" -eq 0 ]; then
  echo "    No tasks."
fi

echo ""
echo "── Next Actions ─────────────────────────────────────────────"
if [ -n "$next_actions" ]; then
  printf '%b' "$next_actions"
else
  echo "    No open tasks remaining."
fi

echo ""
exit 0

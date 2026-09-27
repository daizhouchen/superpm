#!/bin/bash
# sprint-status.sh — Sprint tracking: show active sprint status

set -e

CLAUDE_DIR=".claude"

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

if [ ! -d "$CLAUDE_DIR/sprints" ]; then
  echo "No sprints directory found. Run init.sh first."
  exit 0
fi

echo "========================================"
echo "  SPRINT STATUS"
echo "========================================"
echo ""

# Find active sprint
active_sprint=""
for sprint_file in "$CLAUDE_DIR"/sprints/sprint-*.md; do
  [ ! -f "$sprint_file" ] && continue
  status=$(get_field "$sprint_file" "status") || true
  if [ "$status" = "active" ]; then
    active_sprint="$sprint_file"
    break
  fi
done

if [ -z "$active_sprint" ]; then
  echo "  No active sprint found."
  echo "========================================"
  exit 0
fi

sprint_num=$(get_field "$active_sprint" "number") || true
sprint_name=$(get_field "$active_sprint" "name") || true
goal=$(get_field "$active_sprint" "goal") || true
start_date=$(get_field "$active_sprint" "start_date") || true
end_date=$(get_field "$active_sprint" "end_date") || true
capacity=$(get_field "$active_sprint" "capacity_hours") || true
committed=$(get_field "$active_sprint" "committed_hours") || true

echo "  Sprint: #${sprint_num} - ${sprint_name}"
echo "  Goal:   ${goal}"
echo "  Dates:  ${start_date} to ${end_date}"
echo ""

# Calculate days remaining
if [ -n "$end_date" ]; then
  today=$(date +%s 2>/dev/null) || true
  end_ts=$(date -d "$end_date" +%s 2>/dev/null) || true
  if [ -n "$today" ] && [ -n "$end_ts" ]; then
    days_remaining=$(( (end_ts - today) / 86400 ))
    if [ "$days_remaining" -lt 0 ]; then
      echo "  ** Sprint is OVERDUE by $(( -days_remaining )) day(s) **"
    else
      echo "  Days remaining: ${days_remaining}"
    fi
  fi
fi
echo ""

# Find sprint tasks across all epics
echo "--- Sprint Tasks ---"
echo ""

completed_hours=0
total_estimated=0
task_count=0
closed_count=0

printf "  %-8s %-30s %-15s %-12s %-6s\n" "TASK #" "NAME" "EPIC" "STATUS" "EST(h)"
printf "  %-8s %-30s %-15s %-12s %-6s\n" "------" "----" "----" "------" "------"

for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  # Check if epic is in this sprint
  epic_file="$epic_dir/epic.md"
  if [ -f "$epic_file" ]; then
    epic_sprint=$(get_field "$epic_file" "sprint") || true
    [ "$epic_sprint" != "$sprint_num" ] && continue
  else
    continue
  fi

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue
    task_num=$(basename "$task_file" .md)
    name=$(get_field "$task_file" "name") || true
    status=$(get_field "$task_file" "status") || true
    est=$(get_field "$task_file" "estimated_hours") || true
    act=$(get_field "$task_file" "actual_hours") || true

    task_count=$((task_count + 1))
    total_estimated=$((total_estimated + ${est:-0}))

    if [ "$status" = "closed" ]; then
      closed_count=$((closed_count + 1))
      completed_hours=$((completed_hours + ${act:-${est:-0}}))
    fi

    if [ ${#name} -gt 30 ]; then
      name="${name:0:27}..."
    fi
    printf "  %-8s %-30s %-15s %-12s %-6s\n" "#$task_num" "$name" "$epic_name" "$status" "${est:-?}"
  done
done

echo ""
echo "--- Summary ---"
echo ""
echo "  Capacity:  ${capacity:-?}h"
echo "  Committed: ${committed:-?}h"
echo "  Completed: ${completed_hours}h (${closed_count}/${task_count} tasks)"
echo "  Remaining: $((total_estimated - completed_hours))h estimated"
echo ""
echo "========================================"

exit 0

#!/bin/bash
# velocity.sh — Velocity report across sprints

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
echo "  VELOCITY REPORT"
echo "========================================"
echo ""

total_velocity=0
sprint_count=0

printf "  %-10s %-25s %-10s %-12s %-10s\n" "SPRINT" "NAME" "STATUS" "COMMITTED" "COMPLETED"
printf "  %-10s %-25s %-10s %-12s %-10s\n" "------" "----" "------" "---------" "---------"

for sprint_file in "$CLAUDE_DIR"/sprints/sprint-*.md; do
  [ ! -f "$sprint_file" ] && continue

  sprint_num=$(get_field "$sprint_file" "number") || true
  sprint_name=$(get_field "$sprint_file" "name") || true
  status=$(get_field "$sprint_file" "status") || true
  committed=$(get_field "$sprint_file" "committed_hours") || true
  velocity=$(get_field "$sprint_file" "velocity") || true

  # Calculate completed hours from tasks in this sprint
  completed_hours=0
  for epic_dir in "$CLAUDE_DIR"/epics/*/; do
    [ ! -d "$epic_dir" ] && continue
    [ "$(basename "$epic_dir")" = "archived" ] && continue

    epic_file="$epic_dir/epic.md"
    [ ! -f "$epic_file" ] && continue
    epic_sprint=$(get_field "$epic_file" "sprint") || true
    [ "$epic_sprint" != "$sprint_num" ] && continue

    for task_file in "$epic_dir"[0-9]*.md; do
      [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
      [ ! -f "$task_file" ] && continue
      task_status=$(get_field "$task_file" "status") || true
      if [ "$task_status" = "closed" ]; then
        act=$(get_field "$task_file" "actual_hours") || true
        est=$(get_field "$task_file" "estimated_hours") || true
        completed_hours=$((completed_hours + ${act:-${est:-0}}))
      fi
    done
  done

  printf "  %-10s %-25s %-10s %-12s %-10s\n" "#${sprint_num}" "${sprint_name}" "${status}" "${committed:-?}h" "${completed_hours}h"

  if [ "$status" = "completed" ] || [ "$status" = "active" ]; then
    total_velocity=$((total_velocity + completed_hours))
    sprint_count=$((sprint_count + 1))
  fi
done

echo ""
echo "--- Summary ---"
echo ""

if [ "$sprint_count" -gt 0 ]; then
  avg=$((total_velocity / sprint_count))
  echo "  Sprints tracked: ${sprint_count}"
  echo "  Total completed: ${total_velocity}h"
  echo "  Average velocity: ${avg}h/sprint"
else
  echo "  No completed sprints to calculate velocity."
fi

echo ""
echo "========================================"

exit 0

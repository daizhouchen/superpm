#!/bin/bash
# in-progress.sh — Show active work items (tasks and epics currently in progress)

set -e

CLAUDE_DIR=".claude"

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

if [ ! -d "$CLAUDE_DIR/epics" ]; then
  echo "No epics directory found. Run init.sh first."
  exit 0
fi

echo "========================================"
echo "  IN-PROGRESS WORK ITEMS"
echo "========================================"
echo ""

task_count=0
epic_count=0

# --- Active Tasks ---
echo "--- Active Tasks ---"
echo ""

found_tasks=false
for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue

    status=$(get_field "$task_file" "status") || true
    [ "$status" != "in-progress" ] && continue

    found_tasks=true
    task_count=$((task_count + 1))

    name=$(get_field "$task_file" "name") || true
    priority=$(get_field "$task_file" "priority") || true
    severity=$(get_field "$task_file" "severity") || true
    estimated=$(get_field "$task_file" "estimated_hours") || true
    actual=$(get_field "$task_file" "actual_hours") || true
    task_num=$(basename "$task_file" .md)

    # Check for progress updates
    completion="N/A"
    hours_logged="${actual:-0}"
    progress_file="$epic_dir/updates/${task_num}/progress.md"
    if [ -f "$progress_file" ]; then
      comp=$(get_field "$progress_file" "completion") || true
      [ -n "$comp" ] && completion="$comp"
      hl=$(get_field "$progress_file" "hours_logged") || true
      [ -n "$hl" ] && hours_logged="$hl"
    fi

    printf "  #%-6s %-40s\n" "$task_num" "$name"
    printf "           Epic: %-20s Priority: %-4s Severity: %s\n" "$epic_name" "${priority:-N/A}" "${severity:-N/A}"
    printf "           Completion: %-10s Time: %sh / %sh estimated\n" "$completion" "$hours_logged" "${estimated:-?}"
    echo ""
  done
done

if [ "$found_tasks" = false ]; then
  echo "  No tasks currently in progress."
  echo ""
fi

# --- Active Epics ---
echo "--- Active Epics ---"
echo ""

found_epics=false
for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  epic_file="$epic_dir/epic.md"
  [ ! -f "$epic_file" ] && continue

  status=$(get_field "$epic_file" "status") || true
  [ "$status" != "in-progress" ] && continue

  found_epics=true
  epic_count=$((epic_count + 1))

  priority=$(get_field "$epic_file" "priority") || true
  est_hours=$(get_field "$epic_file" "estimated_hours") || true
  act_hours=$(get_field "$epic_file" "actual_hours") || true

  # Count tasks in this epic
  total_tasks=0
  closed_tasks=0
  for tf in "$epic_dir"[0-9]*.md; do
    [[ "${tf##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$tf" ] && continue
    total_tasks=$((total_tasks + 1))
    ts=$(get_field "$tf" "status") || true
    [ "$ts" = "closed" ] && closed_tasks=$((closed_tasks + 1))
  done

  printf "  %-30s Priority: %-4s Tasks: %d/%d\n" "$epic_name" "${priority:-N/A}" "$closed_tasks" "$total_tasks"
  printf "  %30s Hours: %s/%s\n" "" "${act_hours:-0}" "${est_hours:-?}"
  echo ""
done

if [ "$found_epics" = false ]; then
  echo "  No epics currently in progress."
  echo ""
fi

# --- Summary ---
echo "========================================"
printf "  Total: %d active task(s), %d active epic(s)\n" "$task_count" "$epic_count"
echo "========================================"

exit 0

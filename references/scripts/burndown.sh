#!/bin/bash
# burndown.sh — Text-based burndown chart for the active sprint

set -e

CLAUDE_DIR=".claude"

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

if [ ! -d "$CLAUDE_DIR/sprints" ]; then
  echo "No sprints directory found. Run init.sh first."
  exit 0
fi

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
  echo "No active sprint found."
  exit 0
fi

sprint_num=$(get_field "$active_sprint" "number") || true
sprint_name=$(get_field "$active_sprint" "name") || true
start_date=$(get_field "$active_sprint" "start_date") || true
end_date=$(get_field "$active_sprint" "end_date") || true
committed=$(get_field "$active_sprint" "committed_hours") || true

echo "========================================"
echo "  BURNDOWN - Sprint #${sprint_num}: ${sprint_name}"
echo "========================================"
echo ""

# Calculate total and completed hours from sprint tasks
total_hours=0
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
    est=$(get_field "$task_file" "estimated_hours") || true
    status=$(get_field "$task_file" "status") || true
    act=$(get_field "$task_file" "actual_hours") || true

    total_hours=$((total_hours + ${est:-0}))
    if [ "$status" = "closed" ]; then
      completed_hours=$((completed_hours + ${act:-${est:-0}}))
    fi
  done
done

remaining=$((total_hours - completed_hours))
[ "$remaining" -lt 0 ] && remaining=0

# Calculate sprint duration and progress
if [ -n "$start_date" ] && [ -n "$end_date" ]; then
  start_ts=$(date -d "$start_date" +%s 2>/dev/null) || true
  end_ts=$(date -d "$end_date" +%s 2>/dev/null) || true
  now_ts=$(date +%s 2>/dev/null) || true

  if [ -n "$start_ts" ] && [ -n "$end_ts" ] && [ -n "$now_ts" ]; then
    total_days=$(( (end_ts - start_ts) / 86400 ))
    elapsed_days=$(( (now_ts - start_ts) / 86400 ))
    [ "$elapsed_days" -lt 0 ] && elapsed_days=0
    [ "$elapsed_days" -gt "$total_days" ] && elapsed_days=$total_days
  else
    total_days=14
    elapsed_days=7
  fi
else
  total_days=14
  elapsed_days=7
fi

echo "  Total hours:     ${total_hours}h"
echo "  Completed hours: ${completed_hours}h"
echo "  Remaining hours: ${remaining}h"
echo "  Sprint progress: Day ${elapsed_days}/${total_days}"
echo ""

# Draw simple burndown chart
echo "  Hours"
chart_width=40
max_val=$total_hours
[ "$max_val" -eq 0 ] && max_val=1

# Ideal line: total_hours at day 0, 0 at day total_days
# Actual: total_hours - completed_hours at current day

for row in $(seq "$total_hours" -$(( (total_hours / 10) > 0 ? total_hours / 10 : 1 )) 0); do
  printf "  %4d |" "$row"
  for col in $(seq 0 $((total_days > chart_width ? chart_width : total_days))); do
    # Ideal value at this column
    if [ "$total_days" -gt 0 ]; then
      ideal=$(( total_hours - (total_hours * col / total_days) ))
    else
      ideal=0
    fi

    if [ "$col" -eq "$elapsed_days" ] && [ "$remaining" -le "$row" ] && [ "$remaining" -ge $((row - (total_hours / 10 > 0 ? total_hours / 10 : 1))) ]; then
      printf "*"
    elif [ "$ideal" -le "$row" ] && [ "$ideal" -ge $((row - (total_hours / 10 > 0 ? total_hours / 10 : 1))) ]; then
      printf "."
    else
      printf " "
    fi
  done
  echo ""
done

printf "       +"
for col in $(seq 0 $((total_days > chart_width ? chart_width : total_days))); do
  printf "-"
done
echo ""
echo "        Days  (. = ideal, * = actual)"
echo ""

if [ "$remaining" -gt 0 ] && [ "$total_days" -gt 0 ] && [ "$elapsed_days" -gt 0 ]; then
  days_left=$((total_days - elapsed_days))
  if [ "$days_left" -gt 0 ]; then
    rate_needed=$((remaining / days_left))
    echo "  Burn rate needed: ~${rate_needed}h/day to finish on time"
  else
    echo "  ** Sprint ended with ${remaining}h remaining! **"
  fi
fi

echo ""
echo "========================================"

exit 0

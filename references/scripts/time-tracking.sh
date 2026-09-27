#!/bin/bash
# time-tracking.sh [epic-name] — Time tracking report (estimated vs actual)

set -e

CLAUDE_DIR=".claude"
EPIC_FILTER="${1:-}"

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

if [ ! -d "$CLAUDE_DIR/epics" ]; then
  echo "No epics directory found. Run init.sh first."
  exit 0
fi

echo "========================================"
echo "  TIME TRACKING REPORT"
if [ -n "$EPIC_FILTER" ]; then
  echo "  Epic: ${EPIC_FILTER}"
fi
echo "========================================"
echo ""

grand_estimated=0
grand_actual=0
over_estimate_count=0

for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  # Filter by epic if specified
  if [ -n "$EPIC_FILTER" ] && [ "$epic_name" != "$EPIC_FILTER" ]; then
    continue
  fi

  epic_estimated=0
  epic_actual=0
  has_tasks=false

  echo "--- Epic: ${epic_name} ---"
  echo ""

  if [ -n "$EPIC_FILTER" ]; then
    printf "  %-8s %-30s %-8s %-8s %-8s %s\n" "TASK #" "NAME" "EST(h)" "ACT(h)" "%" "FLAG"
    printf "  %-8s %-30s %-8s %-8s %-8s %s\n" "------" "----" "------" "------" "---" "----"
  fi

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue
    has_tasks=true

    task_num=$(basename "$task_file" .md)
    name=$(get_field "$task_file" "name") || true
    est=$(get_field "$task_file" "estimated_hours") || true
    act=$(get_field "$task_file" "actual_hours") || true

    est_val=${est:-0}
    act_val=${act:-0}

    epic_estimated=$((epic_estimated + est_val))
    epic_actual=$((epic_actual + act_val))

    # Calculate percentage
    pct="--"
    flag=""
    if [ "$est_val" -gt 0 ]; then
      pct=$((act_val * 100 / est_val))
      if [ "$pct" -gt 150 ]; then
        flag="!! OVER 150% !!"
        over_estimate_count=$((over_estimate_count + 1))
      fi
      pct="${pct}%"
    fi

    if [ -n "$EPIC_FILTER" ]; then
      display_name="$name"
      if [ ${#display_name} -gt 30 ]; then
        display_name="${display_name:0:27}..."
      fi
      printf "  %-8s %-30s %-8s %-8s %-8s %s\n" "#$task_num" "$display_name" "${est_val}h" "${act_val}h" "$pct" "$flag"
    fi
  done

  grand_estimated=$((grand_estimated + epic_estimated))
  grand_actual=$((grand_actual + epic_actual))

  if [ "$has_tasks" = false ]; then
    echo "  No tasks found."
  fi

  # Epic summary
  epic_pct="--"
  if [ "$epic_estimated" -gt 0 ]; then
    epic_pct="$((epic_actual * 100 / epic_estimated))%"
  fi

  echo ""
  printf "  Epic total: %dh estimated, %dh actual (%s)\n" "$epic_estimated" "$epic_actual" "$epic_pct"
  echo ""
done

# Grand summary
echo "========================================"
echo "  TOTAL"
echo ""

grand_pct="--"
if [ "$grand_estimated" -gt 0 ]; then
  grand_pct="$((grand_actual * 100 / grand_estimated))%"
fi

echo "  Estimated: ${grand_estimated}h"
echo "  Actual:    ${grand_actual}h"
echo "  Ratio:     ${grand_pct}"

if [ "$over_estimate_count" -gt 0 ]; then
  echo ""
  echo "  !! ${over_estimate_count} task(s) over 150% of estimate"
fi

echo ""
echo "========================================"

exit 0

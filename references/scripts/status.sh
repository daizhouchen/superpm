#!/bin/bash
set -e

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    PROJECT STATUS                           ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo "  $(date '+%Y-%m-%d %H:%M')"
echo ""

# --- PRDs ---
prd_count=0
if [ -d ".claude/prds" ]; then
  for f in .claude/prds/*.md; do
    [ -f "$f" ] || continue
    prd_count=$((prd_count + 1))
  done
fi
echo "  PRDs: $prd_count"

# --- Epics by status ---
echo ""
echo "── Epics ──────────────────────────────────────────────────────"
epic_backlog=0; epic_planning=0; epic_inprogress=0; epic_review=0; epic_completed=0; epic_total=0
if [ -d ".claude/epics" ]; then
  for epic_dir in .claude/epics/*/; do
    [ -d "$epic_dir" ] || continue
    [[ "$epic_dir" == *"/archived/"* ]] && continue
    epic_file="${epic_dir}epic.md"
    [ -f "$epic_file" ] || continue
    epic_total=$((epic_total + 1))
    es=$(get_field "$epic_file" "status")
    case "$es" in
      backlog)      epic_backlog=$((epic_backlog + 1)) ;;
      planning)     epic_planning=$((epic_planning + 1)) ;;
      in-progress)  epic_inprogress=$((epic_inprogress + 1)) ;;
      review)       epic_review=$((epic_review + 1)) ;;
      completed|done) epic_completed=$((epic_completed + 1)) ;;
      *)            epic_backlog=$((epic_backlog + 1)) ;;
    esac
  done
fi
echo "  Total: $epic_total"
echo "    Backlog:      $epic_backlog"
echo "    Planning:     $epic_planning"
echo "    In-Progress:  $epic_inprogress"
echo "    Review:       $epic_review"
echo "    Completed:    $epic_completed"

# --- Tasks by status ---
echo ""
echo "── Tasks ──────────────────────────────────────────────────────"
task_open=0; task_inprogress=0; task_review=0; task_closed=0; task_total=0
p0=0; p1=0; p2=0; p3=0
risk_items=""
total_estimated=0; total_actual=0

if [ -d ".claude/epics" ]; then
  for epic_dir in .claude/epics/*/; do
    [ -d "$epic_dir" ] || continue
    [[ "$epic_dir" == *"/archived/"* ]] && continue
    epic_name=$(basename "$epic_dir")
    for task_file in "$epic_dir"/[0-9]*.md; do
      [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
      [ -f "$task_file" ] || continue
      task_total=$((task_total + 1))
      ts=$(get_field "$task_file" "status")
      tp=$(get_field "$task_file" "priority")
      tr=$(get_field "$task_file" "risk")
      tn=$(get_field "$task_file" "name")
      te=$(get_field "$task_file" "estimated_hours")
      ta=$(get_field "$task_file" "actual_hours")

      case "$ts" in
        open)         task_open=$((task_open + 1)) ;;
        in-progress)  task_inprogress=$((task_inprogress + 1)) ;;
        review)       task_review=$((task_review + 1)) ;;
        closed|done)  task_closed=$((task_closed + 1)) ;;
      esac

      # Priority breakdown for non-closed tasks
      if [ "$ts" != "closed" ] && [ "$ts" != "done" ]; then
        case "$tp" in
          P0) p0=$((p0 + 1)) ;;
          P1) p1=$((p1 + 1)) ;;
          P2) p2=$((p2 + 1)) ;;
          P3) p3=$((p3 + 1)) ;;
        esac
      fi

      # Risk items
      if [ "$tr" = "high" ] || [ "$tr" = "critical" ]; then
        task_num=$(basename "$task_file" .md)
        risk_items="${risk_items}    [${tr^^}] ${epic_name}/#${task_num} - ${tn} (${tp} / ${ts})\n"
      fi

      # Time budget
      te=${te:-0}; ta=${ta:-0}
      total_estimated=$((total_estimated + te))
      total_actual=$((total_actual + ta))
    done
  done
fi

echo "  Total: $task_total"
echo "    Open:         $task_open"
echo "    In-Progress:  $task_inprogress"
echo "    Review:       $task_review"
echo "    Closed:       $task_closed"

echo ""
echo "── Priority Breakdown (open tasks) ──────────────────────────"
echo "    P0 (Critical): $p0"
echo "    P1 (High):     $p1"
echo "    P2 (Medium):   $p2"
echo "    P3 (Low):      $p3"

echo ""
echo "── Risk Items ─────────────────────────────────────────────────"
if [ -n "$risk_items" ]; then
  printf '%b' "$risk_items"
else
  echo "    No high/critical risk items."
fi

echo ""
echo "── Time Budget ────────────────────────────────────────────────"
echo "    Estimated: ${total_estimated}h"
echo "    Actual:    ${total_actual}h"
if [ "$total_estimated" -gt 0 ]; then
  pct=$((total_actual * 100 / total_estimated))
  echo "    Usage:     ${pct}%"
  if [ "$total_actual" -gt "$total_estimated" ]; then
    over=$((total_actual - total_estimated))
    echo "    ** OVER BUDGET by ${over}h **"
  fi
else
  echo "    No time data recorded."
fi

echo ""
exit 0

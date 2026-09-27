#!/bin/bash
set -e

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║          DAILY STANDUP — $(date '+%A, %Y-%m-%d')            ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# --- Files modified in last 24h ---
echo "── Recently Modified (last 24h) ─────────────────────────────"
recent_count=0
if [ -d ".claude" ]; then
  recent_files=$(find .claude -name "*.md" -type f -mmin -1440 2>/dev/null || true)
  if [ -n "$recent_files" ]; then
    echo "$recent_files" | while read -r f; do
      echo "    $f"
    done
    recent_count=$(echo "$recent_files" | wc -l)
  fi
fi
if [ "$recent_count" -eq 0 ]; then
  echo "    No files modified in the last 24 hours."
fi

# --- In-progress tasks ---
echo ""
echo "── In Progress ────────────────────────────────────────────────"
ip_count=0
if [ -d ".claude/epics" ]; then
  for epic_dir in .claude/epics/*/; do
    [ -d "$epic_dir" ] || continue
    [[ "$epic_dir" == *"/archived/"* ]] && continue
    epic_name=$(basename "$epic_dir")
    for task_file in "$epic_dir"/[0-9]*.md; do
      [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
      [ -f "$task_file" ] || continue
      ts=$(get_field "$task_file" "status")
      [ "$ts" = "in-progress" ] || continue
      ip_count=$((ip_count + 1))
      tn=$(get_field "$task_file" "name")
      task_num=$(basename "$task_file" .md)
      # Check for progress update
      completion="?"
      progress_file="${epic_dir}updates/${task_num}/progress.md"
      if [ -f "$progress_file" ]; then
        completion=$(get_field "$progress_file" "completion")
        completion=${completion:-"?"}
      fi
      echo "    [${epic_name}/#${task_num}] ${tn} (${completion} complete)"
    done
  done
fi
if [ "$ip_count" -eq 0 ]; then
  echo "    No tasks in progress."
fi

# --- Top 3 next available tasks ---
echo ""
echo "── Next Up (top 3 by priority) ──────────────────────────────"
next_tasks=""
if [ -d ".claude/epics" ]; then
  for epic_dir in .claude/epics/*/; do
    [ -d "$epic_dir" ] || continue
    [[ "$epic_dir" == *"/archived/"* ]] && continue
    epic_name=$(basename "$epic_dir")
    for task_file in "$epic_dir"/[0-9]*.md; do
      [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
      [ -f "$task_file" ] || continue
      ts=$(get_field "$task_file" "status")
      [ "$ts" = "open" ] || continue
      tp=$(get_field "$task_file" "priority")
      tn=$(get_field "$task_file" "name")
      task_num=$(basename "$task_file" .md)
      sort_key=9
      case "$tp" in
        P0) sort_key=0 ;; P1) sort_key=1 ;; P2) sort_key=2 ;; P3) sort_key=3 ;;
      esac
      next_tasks="${next_tasks}${sort_key}|${tp}|${epic_name}|#${task_num}|${tn}\n"
    done
  done
fi

if [ -n "$next_tasks" ]; then
  printf '%b' "$next_tasks" | sort -t'|' -k1,1n | head -3 | while IFS='|' read -r _ prio epic num name; do
    echo "    [${prio}] ${epic}/${num} - ${name}"
  done
else
  echo "    No open tasks available."
fi

# --- Quick stats ---
echo ""
echo "── Quick Stats ────────────────────────────────────────────────"
total=0; open=0; ip=0; review=0; closed=0
if [ -d ".claude/epics" ]; then
  for epic_dir in .claude/epics/*/; do
    [ -d "$epic_dir" ] || continue
    [[ "$epic_dir" == *"/archived/"* ]] && continue
    for task_file in "$epic_dir"/[0-9]*.md; do
      [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
      [ -f "$task_file" ] || continue
      total=$((total + 1))
      ts=$(get_field "$task_file" "status")
      case "$ts" in
        open)         open=$((open + 1)) ;;
        in-progress)  ip=$((ip + 1)) ;;
        review)       review=$((review + 1)) ;;
        closed|done)  closed=$((closed + 1)) ;;
      esac
    done
  done
fi
echo "    Total tasks:  $total"
echo "    Open:         $open"
echo "    In progress:  $ip"
echo "    Review:       $review"
echo "    Closed:       $closed"
if [ "$total" -gt 0 ]; then
  pct=$((closed * 100 / total))
  echo "    Completion:   ${pct}%"
fi

echo ""
exit 0

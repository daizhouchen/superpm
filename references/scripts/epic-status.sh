#!/bin/bash
set -e

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

if [ -z "$1" ]; then
  echo "Usage: epic-status.sh <epic-name>"
  exit 0
fi

epic_name="$1"
epic_dir=".claude/epics/${epic_name}"
epic_file="${epic_dir}/epic.md"

if [ ! -f "$epic_file" ]; then
  echo "Epic not found: $epic_name"
  exit 0
fi

es=$(get_field "$epic_file" "status")
ep=$(get_field "$epic_file" "progress")
eh=$(get_field "$epic_file" "estimated_hours")
ea=$(get_field "$epic_file" "actual_hours")
eh=${eh:-0}; ea=${ea:-0}

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Epic Status: ${epic_name}"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "  Status: ${es:-unknown}"

# --- 20-char progress bar ---
pct="${ep%%%}"
pct=${pct:-0}
filled=$((pct * 20 / 100))
empty=$((20 - filled))
bar=""
for ((i=0; i<filled; i++)); do bar="${bar}█"; done
for ((i=0; i<empty; i++)); do bar="${bar}░"; done
echo "  Progress: [${bar}] ${pct}%"

# --- Task breakdown ---
echo ""
echo "── Task Breakdown ─────────────────────────────────────────────"
t_open=0; t_ip=0; t_review=0; t_closed=0; t_total=0
p0=0; p1=0; p2=0; p3=0
blockers=""

for task_file in "$epic_dir"/[0-9]*.md; do
  [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
  [ -f "$task_file" ] || continue
  t_total=$((t_total + 1))
  ts=$(get_field "$task_file" "status")
  tp=$(get_field "$task_file" "priority")
  tn=$(get_field "$task_file" "name")
  tr=$(get_field "$task_file" "risk")
  task_num=$(basename "$task_file" .md)

  case "$ts" in
    open)         t_open=$((t_open + 1)) ;;
    in-progress)  t_ip=$((t_ip + 1)) ;;
    review)       t_review=$((t_review + 1)) ;;
    closed|done)  t_closed=$((t_closed + 1)) ;;
  esac

  # Priority (non-closed only)
  if [ "$ts" != "closed" ] && [ "$ts" != "done" ]; then
    case "$tp" in
      P0) p0=$((p0 + 1)) ;;
      P1) p1=$((p1 + 1)) ;;
      P2) p2=$((p2 + 1)) ;;
      P3) p3=$((p3 + 1)) ;;
    esac
  fi

  # Blockers: high/critical risk in-progress or open tasks
  if [ "$tr" = "high" ] || [ "$tr" = "critical" ]; then
    if [ "$ts" != "closed" ] && [ "$ts" != "done" ]; then
      blockers="${blockers}    [${tr}] #${task_num} - ${tn} (${ts})\n"
    fi
  fi
done

echo "    Open:         $t_open"
echo "    In-Progress:  $t_ip"
echo "    Review:       $t_review"
echo "    Closed:       $t_closed"
echo "    ─────────────────"
echo "    Total:        $t_total"

# Visual breakdown bar
if [ "$t_total" -gt 0 ]; then
  echo ""
  c_bar=$((t_closed * 20 / t_total))
  i_bar=$((t_ip * 20 / t_total))
  r_bar=$((t_review * 20 / t_total))
  o_bar=$((20 - c_bar - i_bar - r_bar))
  [ "$o_bar" -lt 0 ] && o_bar=0
  visual=""
  for ((i=0; i<c_bar; i++)); do visual+="█"; done
  for ((i=0; i<i_bar; i++)); do visual+="▓"; done
  for ((i=0; i<r_bar; i++)); do visual+="▒"; done
  for ((i=0; i<o_bar; i++)); do visual+="░"; done
  echo "  [${visual}]"
  echo "  █=done ▓=in-progress ▒=review ░=open"
fi

# --- Priority breakdown ---
echo ""
echo "── Priority (open tasks) ────────────────────────────────────"
echo "    P0 (Critical): $p0"
echo "    P1 (High):     $p1"
echo "    P2 (Medium):   $p2"
echo "    P3 (Low):      $p3"

# --- Time budget ---
echo ""
echo "── Time Budget ────────────────────────────────────────────────"
if [ "$eh" -eq 0 ] && [ "$ea" -eq 0 ]; then
  echo "    No time data recorded."
else
  if [ "$eh" -gt 0 ]; then
    pct_time=$((ea * 100 / eh))
    remaining=$((eh - ea))
  else
    pct_time=0
    remaining=0
  fi
  echo "    Estimated: ${eh}h"
  echo "    Actual:    ${ea}h"
  echo "    Remaining: ${remaining}h"
  echo "    Usage:     ${pct_time}%"

  if [ "$eh" -gt 0 ]; then
    t_filled=$((pct_time * 20 / 100))
    [ "$t_filled" -gt 20 ] && t_filled=20
    t_empty=$((20 - t_filled))
    t_bar=""
    for ((i=0; i<t_filled; i++)); do t_bar+="█"; done
    for ((i=0; i<t_empty; i++)); do t_bar+="░"; done
    echo "    [${t_bar}] ${pct_time}%"
  fi

  if [ "$ea" -gt "$eh" ] && [ "$eh" -gt 0 ]; then
    over=$((ea - eh))
    echo "    ** OVER BUDGET by ${over}h **"
  fi
fi

# --- Blockers ---
echo ""
echo "── Blockers (high/critical risk) ────────────────────────────"
if [ -n "$blockers" ]; then
  printf '%b' "$blockers"
else
  echo "    No blockers."
fi

echo ""
exit 0

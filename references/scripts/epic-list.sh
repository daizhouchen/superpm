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

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                      EPIC LIST                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

if [ ! -d ".claude/epics" ]; then
  echo "No epics directory found."
  exit 0
fi

# Collect epics into groups
backlog_list=""
inprogress_list=""
review_list=""
completed_list=""

for epic_dir in .claude/epics/*/; do
  [ -d "$epic_dir" ] || continue
  [[ "$epic_dir" == *"/archived/"* ]] && continue
  epic_file="${epic_dir}epic.md"
  [ -f "$epic_file" ] || continue

  en=$(get_field "$epic_file" "name")
  es=$(get_field "$epic_file" "status")
  ep=$(get_field "$epic_file" "progress")
  epr=$(get_field "$epic_file" "priority")
  er=$(get_field "$epic_file" "risk")

  # Count tasks
  task_count=0
  for tf in "$epic_dir"/[0-9]*.md; do
    [[ "${tf##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ -f "$tf" ] || continue
    task_count=$((task_count + 1))
  done

  bar=$(progress_bar "$ep")
  line="    $(printf '%-20s' "$en") ${bar}  tasks:${task_count}  ${epr}  risk:${er}\n"

  case "$es" in
    backlog|planning) backlog_list="${backlog_list}${line}" ;;
    in-progress)      inprogress_list="${inprogress_list}${line}" ;;
    review)           review_list="${review_list}${line}" ;;
    completed|done)   completed_list="${completed_list}${line}" ;;
    *)                backlog_list="${backlog_list}${line}" ;;
  esac
done

echo "── Backlog / Planning ───────────────────────────────────────"
if [ -n "$backlog_list" ]; then
  printf '%b' "$backlog_list"
else
  echo "    (none)"
fi

echo ""
echo "── In Progress ────────────────────────────────────────────────"
if [ -n "$inprogress_list" ]; then
  printf '%b' "$inprogress_list"
else
  echo "    (none)"
fi

echo ""
echo "── Review ─────────────────────────────────────────────────────"
if [ -n "$review_list" ]; then
  printf '%b' "$review_list"
else
  echo "    (none)"
fi

echo ""
echo "── Completed ──────────────────────────────────────────────────"
if [ -n "$completed_list" ]; then
  printf '%b' "$completed_list"
else
  echo "    (none)"
fi

echo ""
exit 0

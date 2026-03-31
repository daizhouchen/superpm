#!/bin/bash
set -e

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                       PRD LIST                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

if [ ! -d ".claude/prds" ]; then
  echo "No PRDs directory found."
  exit 0
fi

backlog_list=""
active_list=""
completed_list=""

for f in .claude/prds/*.md; do
  [ -f "$f" ] || continue
  pn=$(get_field "$f" "name")
  ps=$(get_field "$f" "status")
  pp=$(get_field "$f" "priority")
  pr=$(get_field "$f" "risk")
  pd=$(get_field "$f" "description")

  # Truncate long descriptions
  if [ ${#pd} -gt 60 ]; then
    pd="${pd:0:57}..."
  fi

  risk_tag=""
  case "$pr" in
    critical) risk_tag=" [!!]" ;;
    high)     risk_tag=" [!]" ;;
    medium)   risk_tag=" [~]" ;;
  esac

  line="    $(printf '%-28s' "$pn")  ${pp:-??}${risk_tag}\n"
  if [ -n "$pd" ]; then
    line="${line}      ${pd}\n"
  fi

  case "$ps" in
    active)           active_list="${active_list}${line}" ;;
    completed|done)   completed_list="${completed_list}${line}" ;;
    *)                backlog_list="${backlog_list}${line}" ;;
  esac
done

echo "── Backlog ────────────────────────────────────────────────────"
if [ -n "$backlog_list" ]; then
  printf '%b' "$backlog_list"
else
  echo "    (none)"
fi

echo ""
echo "── Active ─────────────────────────────────────────────────────"
if [ -n "$active_list" ]; then
  printf '%b' "$active_list"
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

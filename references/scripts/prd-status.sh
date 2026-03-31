#!/bin/bash
set -e

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    PRD STATUS REPORT                        ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

if [ ! -d ".claude/prds" ]; then
  echo "No PRDs directory found."
  exit 0
fi

# Count by status
backlog=0; active=0; completed=0; total=0

for f in .claude/prds/*.md; do
  [ -f "$f" ] || continue
  total=$((total + 1))
  ps=$(get_field "$f" "status")
  case "$ps" in
    active)           active=$((active + 1)) ;;
    completed|done)   completed=$((completed + 1)) ;;
    *)                backlog=$((backlog + 1)) ;;
  esac
done

# --- Status distribution ---
echo "── Status Distribution ────────────────────────────────────────"
draw_bar() {
  local label="$1" count="$2" max="$3"
  local width=0
  if [ "$max" -gt 0 ]; then
    width=$((count * 30 / max))
  fi
  local bar=""
  for ((i=0; i<width; i++)); do bar+="█"; done
  printf "    %-12s %s %d\n" "$label" "$bar" "$count"
}

max_val=$backlog
[ "$active" -gt "$max_val" ] && max_val=$active
[ "$completed" -gt "$max_val" ] && max_val=$completed

draw_bar "Backlog" "$backlog" "$max_val"
draw_bar "Active" "$active" "$max_val"
draw_bar "Completed" "$completed" "$max_val"
echo "    ────────────────────────────────────────"
echo "    Total: $total"

# --- Recent activity ---
echo ""
echo "── Recent Activity (last 5 modified) ────────────────────────"
count=0
recent=$(find .claude/prds -name '*.md' -type f -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -5 || true)
if [ -n "$recent" ]; then
  echo "$recent" | while read -r _ filepath; do
    [ -f "$filepath" ] || continue
    pn=$(get_field "$filepath" "name")
    ps=$(get_field "$filepath" "status")
    mod_date=$(date -r "$filepath" '+%Y-%m-%d %H:%M' 2>/dev/null || echo "unknown")
    printf "    %-28s  %-12s  %s\n" "$pn" "${ps:-??}" "$mod_date"
  done
else
  echo "    No PRDs found."
fi

# --- Next actions ---
echo ""
echo "── Next Actions ─────────────────────────────────────────────"
action_count=0

# High-priority backlog items
for f in .claude/prds/*.md; do
  [ -f "$f" ] || continue
  ps=$(get_field "$f" "status")
  pp=$(get_field "$f" "priority")
  pn=$(get_field "$f" "name")
  if [ "$ps" = "backlog" ] && [ "$pp" = "P0" ]; then
    echo "    -> Activate P0 backlog item: $pn"
    action_count=$((action_count + 1))
  fi
done

# Active PRDs without epics
if [ -d ".claude/epics" ]; then
  for f in .claude/prds/*.md; do
    [ -f "$f" ] || continue
    ps=$(get_field "$f" "status")
    [ "$ps" = "active" ] || continue
    pn=$(get_field "$f" "name")
    prd_path=".claude/prds/$(basename "$f")"
    has_epic=false
    for epic_dir in .claude/epics/*/; do
      [ -d "$epic_dir" ] || continue
      [[ "$epic_dir" == *"/archived/"* ]] && continue
      ef="${epic_dir}epic.md"
      [ -f "$ef" ] || continue
      prd_ref=$(get_field "$ef" "prd")
      if [ "$prd_ref" = "$prd_path" ] || [ "$prd_ref" = "$pn" ]; then
        has_epic=true
        break
      fi
    done
    if [ "$has_epic" = false ]; then
      echo "    -> Create epics for active PRD: $pn"
      action_count=$((action_count + 1))
    fi
  done
fi

if [ "$action_count" -eq 0 ]; then
  echo "    No immediate actions needed."
fi

echo ""
exit 0

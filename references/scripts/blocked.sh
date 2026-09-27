#!/bin/bash
# blocked.sh — Show blocked tasks (open tasks with unmet dependencies)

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
echo "  BLOCKED TASKS"
echo "========================================"
echo ""

# Build maps: task_num -> status, task_num -> name
declare -A task_status_map
declare -A task_name_map

for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  [ "$(basename "$epic_dir")" = "archived" ] && continue
  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue
    task_num=$(basename "$task_file" .md)
    status=$(get_field "$task_file" "status") || true
    name=$(get_field "$task_file" "name") || true
    task_status_map["$task_num"]="$status"
    task_name_map["$task_num"]="$name"
  done
done

blocked_count=0
p0_blocked=0

for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue

    status=$(get_field "$task_file" "status") || true
    [ "$status" != "open" ] && [ "$status" != "in-progress" ] && continue

    task_num=$(basename "$task_file" .md)
    name=$(get_field "$task_file" "name") || true
    priority=$(get_field "$task_file" "priority") || true

    deps_line=$(get_field "$task_file" "depends_on") || true

    # Skip tasks with no dependencies
    if [ -z "$deps_line" ] || [ "$deps_line" = "[]" ]; then
      continue
    fi

    # Check each dependency
    deps=$(echo "$deps_line" | tr -d '[]' | tr ',' ' ')
    unmet_deps=()
    for dep in $deps; do
      dep=$(echo "$dep" | tr -d ' "'"'"'')
      [ -z "$dep" ] && continue
      dep_status="${task_status_map[$dep]:-unknown}"
      if [ "$dep_status" != "closed" ]; then
        dep_name="${task_name_map[$dep]:-Unknown Task}"
        unmet_deps+=("#${dep} (${dep_name}) [${dep_status}]")
      fi
    done

    [ ${#unmet_deps[@]} -eq 0 ] && continue

    blocked_count=$((blocked_count + 1))

    if [ "${priority:-}" = "P0" ]; then
      p0_blocked=$((p0_blocked + 1))
      printf "  !! URGENT !! "
    else
      printf "  "
    fi

    printf "#%-6s %-35s [%s] Epic: %s\n" "$task_num" "$name" "${priority:-N/A}" "$epic_name"
    echo "           Waiting for:"
    for ud in "${unmet_deps[@]}"; do
      echo "             - $ud"
    done
    echo ""
  done
done

if [ "$blocked_count" -eq 0 ]; then
  echo "  No blocked tasks found. All clear!"
  echo ""
fi

# --- Summary ---
echo "========================================"
printf "  Total: %d blocked task(s)" "$blocked_count"
if [ "$p0_blocked" -gt 0 ]; then
  printf "  *** %d P0 TASK(S) BLOCKED -- URGENT ***" "$p0_blocked"
fi
echo ""
echo "========================================"

exit 0

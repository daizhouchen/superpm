#!/bin/bash
# next.sh — Show available next tasks sorted by priority (no unmet dependencies)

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
echo "  NEXT AVAILABLE TASKS"
echo "========================================"
echo ""

# Build a map of closed task numbers for dependency checking
declare -A closed_tasks
for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  [ "$(basename "$epic_dir")" = "archived" ] && continue
  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue
    status=$(get_field "$task_file" "status") || true
    if [ "$status" = "closed" ]; then
      task_num=$(basename "$task_file" .md)
      closed_tasks["$task_num"]=1
    fi
  done
done

# Collect available tasks
available_tasks=()

for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue

    status=$(get_field "$task_file" "status") || true
    [ "$status" != "open" ] && continue

    task_num=$(basename "$task_file" .md)
    name=$(get_field "$task_file" "name") || true
    priority=$(get_field "$task_file" "priority") || true
    severity=$(get_field "$task_file" "severity") || true

    # Extract depends_on list
    deps_line=$(get_field "$task_file" "depends_on") || true

    # Check if all dependencies are met
    all_deps_met=true
    if [ -n "$deps_line" ] && [ "$deps_line" != "[]" ]; then
      deps=$(echo "$deps_line" | tr -d '[]' | tr ',' ' ')
      for dep in $deps; do
        dep=$(echo "$dep" | tr -d ' "'"'"'')
        [ -z "$dep" ] && continue
        if [ -z "${closed_tasks[$dep]+x}" ]; then
          all_deps_met=false
          break
        fi
      done
    fi

    [ "$all_deps_met" = false ] && continue

    # Sort key: P0=0, P1=1, P2=2, P3=3
    case "${priority:-P3}" in
      P0) sort_key=0 ;; P1) sort_key=1 ;; P2) sort_key=2 ;; P3) sort_key=3 ;; *) sort_key=9 ;;
    esac

    available_tasks+=("${sort_key}|${task_num}|${name}|${epic_name}|${priority:-N/A}|${severity:-N/A}")
  done
done

if [ ${#available_tasks[@]} -eq 0 ]; then
  echo "  No available tasks found."
  echo "  All open tasks have unmet dependencies, or there are no open tasks."
  echo ""
  echo "========================================"
  echo "  Total: 0 available task(s)"
  echo "========================================"
  exit 0
fi

# Sort by priority
IFS=$'\n' sorted=($(printf '%s\n' "${available_tasks[@]}" | sort -t'|' -k1,1n))
unset IFS

printf "  %-8s %-35s %-18s %-6s %-6s\n" "TASK #" "NAME" "EPIC" "PRI" "SIZE"
printf "  %-8s %-35s %-18s %-6s %-6s\n" "------" "---" "----" "---" "----"

for entry in "${sorted[@]}"; do
  IFS='|' read -r _ task_num name epic priority severity <<< "$entry"
  if [ ${#name} -gt 35 ]; then
    name="${name:0:32}..."
  fi
  printf "  %-8s %-35s %-18s %-6s %-6s\n" "#$task_num" "$name" "$epic" "$priority" "$severity"
done

echo ""
echo "========================================"
printf "  Total: %d available task(s)\n" "${#sorted[@]}"
echo "========================================"

exit 0

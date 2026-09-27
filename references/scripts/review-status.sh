#!/bin/bash
# review-status.sh — Show tasks in review phase with PR/MR links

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
echo "  REVIEW STATUS"
echo "========================================"
echo ""

review_count=0

printf "  %-8s %-30s %-15s %-8s %s\n" "TASK #" "NAME" "EPIC" "PRI" "PR/MR URL"
printf "  %-8s %-30s %-15s %-8s %s\n" "------" "----" "----" "---" "---------"

for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue

    status=$(get_field "$task_file" "status") || true
    [ "$status" != "review" ] && continue

    review_count=$((review_count + 1))
    task_num=$(basename "$task_file" .md)
    name=$(get_field "$task_file" "name") || true
    priority=$(get_field "$task_file" "priority") || true
    github=$(get_field "$task_file" "github") || true
    assignee=$(get_field "$task_file" "assignee") || true

    if [ ${#name} -gt 30 ]; then
      name="${name:0:27}..."
    fi

    printf "  %-8s %-30s %-15s %-8s %s\n" "#$task_num" "$name" "$epic_name" "${priority:-N/A}" "${github:-no PR}"
    if [ -n "$assignee" ]; then
      printf "  %8s Assignee: %s\n" "" "$assignee"
    fi
  done
done

echo ""

if [ "$review_count" -eq 0 ]; then
  echo "  No tasks currently in review."
fi

echo ""
echo "========================================"
printf "  Total: %d task(s) in review\n" "$review_count"
echo "========================================"

exit 0

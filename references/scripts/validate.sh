#!/bin/bash
# validate.sh — System validation: structure, frontmatter, deps, quality gates

set -e

CLAUDE_DIR=".claude"
errors=0
warnings=0

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

echo "========================================"
echo "  SUPERPM VALIDATION"
echo "========================================"
echo ""

# --- 1. Directory Structure ---
echo "--- Directory Structure ---"
echo ""

for dir in "$CLAUDE_DIR" "$CLAUDE_DIR/prds" "$CLAUDE_DIR/epics" "$CLAUDE_DIR/sprints"; do
  if [ -d "$dir" ]; then
    echo "  [OK] $dir"
  else
    echo "  [FAIL] $dir missing"
    errors=$((errors + 1))
  fi
done
echo ""

# --- 2. PRD Validation ---
echo "--- PRD Validation ---"
echo ""

for prd_file in "$CLAUDE_DIR"/prds/*.md; do
  [ ! -f "$prd_file" ] && continue
  prd_name=$(basename "$prd_file" .md)

  for field in name status priority risk; do
    val=$(get_field "$prd_file" "$field") || true
    if [ -z "$val" ]; then
      echo "  [WARN] PRD '$prd_name' missing field: $field"
      warnings=$((warnings + 1))
    fi
  done
done
echo "  PRD validation complete."
echo ""

# --- 3. Epic/Task Frontmatter ---
echo "--- Task Frontmatter Validation ---"
echo ""

required_task_fields="name status priority"
recommended_task_fields="estimated_hours severity risk"

# Build task maps for dependency checking
declare -A all_task_nums
declare -A task_status_map

for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  # Validate epic.md
  epic_file="$epic_dir/epic.md"
  if [ ! -f "$epic_file" ]; then
    echo "  [FAIL] Epic '$epic_name' missing epic.md"
    errors=$((errors + 1))
  else
    for field in name status priority; do
      val=$(get_field "$epic_file" "$field") || true
      if [ -z "$val" ]; then
        echo "  [WARN] Epic '$epic_name/epic.md' missing field: $field"
        warnings=$((warnings + 1))
      fi
    done
  fi

  # Validate task files
  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue
    task_num=$(basename "$task_file" .md)
    task_label="${epic_name}/#${task_num}"
    all_task_nums["$task_num"]=1
    task_status_map["$task_num"]=$(get_field "$task_file" "status") || true

    # Required fields
    for field in $required_task_fields; do
      val=$(get_field "$task_file" "$field") || true
      if [ -z "$val" ]; then
        echo "  [FAIL] Task $task_label missing required field: $field"
        errors=$((errors + 1))
      fi
    done

    # Recommended fields
    for field in $recommended_task_fields; do
      val=$(get_field "$task_file" "$field") || true
      if [ -z "$val" ]; then
        echo "  [WARN] Task $task_label missing field: $field"
        warnings=$((warnings + 1))
      fi
    done

    # Check acceptance criteria
    if ! grep -q "## Acceptance Criteria" "$task_file" 2>/dev/null; then
      echo "  [WARN] Task $task_label missing Acceptance Criteria section"
      warnings=$((warnings + 1))
    fi
  done
done
echo ""

# --- 4. Dependency Integrity ---
echo "--- Dependency Validation ---"
echo ""

dep_errors=0
for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue
    task_num=$(basename "$task_file" .md)
    deps_line=$(get_field "$task_file" "depends_on") || true

    if [ -z "$deps_line" ] || [ "$deps_line" = "[]" ]; then
      continue
    fi

    deps=$(echo "$deps_line" | tr -d '[]' | tr ',' ' ')
    for dep in $deps; do
      dep=$(echo "$dep" | tr -d ' "'"'"'')
      [ -z "$dep" ] && continue

      if [ -z "${all_task_nums[$dep]+x}" ]; then
        echo "  [FAIL] Task ${epic_name}/#${task_num} depends on #${dep} which does not exist"
        errors=$((errors + 1))
        dep_errors=$((dep_errors + 1))
      fi

      # Check for self-dependency
      if [ "$dep" = "$task_num" ]; then
        echo "  [FAIL] Task ${epic_name}/#${task_num} depends on itself (circular)"
        errors=$((errors + 1))
        dep_errors=$((dep_errors + 1))
      fi
    done
  done
done

if [ "$dep_errors" -eq 0 ]; then
  echo "  All dependencies valid."
fi
echo ""

# --- 5. High-risk tasks impact analysis ---
echo "--- Impact Analysis Check ---"
echo ""

impact_missing=0
for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue
    risk=$(get_field "$task_file" "risk") || true
    status=$(get_field "$task_file" "status") || true
    [ "$status" = "closed" ] && continue

    if [ "$risk" = "high" ] || [ "$risk" = "critical" ]; then
      task_num=$(basename "$task_file" .md)
      impact_file="$epic_dir/${task_num}-impact.md"
      # Accept the legacy nested path as well.
      if [ ! -f "$impact_file" ]; then
        impact_file="$epic_dir/updates/${task_num}/impact-analysis.md"
      fi
      if [ ! -f "$impact_file" ]; then
        echo "  [WARN] High-risk task ${epic_name}/#${task_num} missing impact analysis"
        impact_missing=$((impact_missing + 1))
        warnings=$((warnings + 1))
      fi
    fi
  done
done

if [ "$impact_missing" -eq 0 ]; then
  echo "  All high-risk tasks have impact analysis."
fi
echo ""

# --- Summary ---
echo "========================================"
echo "  Validation Summary"
echo ""
echo "  Errors:   ${errors}"
echo "  Warnings: ${warnings}"
echo ""

if [ "$errors" -eq 0 ] && [ "$warnings" -eq 0 ]; then
  echo "  All checks passed!"
elif [ "$errors" -eq 0 ]; then
  echo "  No errors, but ${warnings} warning(s) to address."
else
  echo "  ${errors} error(s) need fixing."
fi

echo "========================================"

if [ "$errors" -gt 0 ]; then
  exit 1
fi
exit 0

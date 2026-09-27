#!/bin/bash
# risk-dashboard.sh — Risk overview across all epics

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
echo "  RISK DASHBOARD"
echo "========================================"
echo ""

critical_count=0
high_count=0
medium_count=0
low_count=0
needs_impact=0

echo "--- High/Critical Risk Tasks ---"
echo ""

found=false
for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  for task_file in "$epic_dir"[0-9]*.md; do
    [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
    [ ! -f "$task_file" ] && continue

    risk=$(get_field "$task_file" "risk") || true
    status=$(get_field "$task_file" "status") || true

    # Count all risks
    case "$risk" in
      critical) critical_count=$((critical_count + 1)) ;;
      high) high_count=$((high_count + 1)) ;;
      medium) medium_count=$((medium_count + 1)) ;;
      low) low_count=$((low_count + 1)) ;;
    esac

    # Only show high/critical that are not closed
    if [ "$risk" = "high" ] || [ "$risk" = "critical" ]; then
      if [ "$status" != "closed" ]; then
        found=true
        task_num=$(basename "$task_file" .md)
        name=$(get_field "$task_file" "name") || true
        priority=$(get_field "$task_file" "priority") || true

        # Check for impact analysis file
        impact_file="$epic_dir/${task_num}-impact.md"
        # Accept the legacy nested path as well.
        if [ ! -f "$impact_file" ]; then
          impact_file="$epic_dir/updates/${task_num}/impact-analysis.md"
        fi
        has_impact="No"
        if [ -f "$impact_file" ]; then
          has_impact="Yes"
        else
          needs_impact=$((needs_impact + 1))
        fi

        risk_label="$risk"
        [ "$risk" = "critical" ] && risk_label="!! CRITICAL !!"

        printf "  #%-6s %-30s [%s] %s\n" "$task_num" "$name" "${priority:-N/A}" "$risk_label"
        printf "           Epic: %-20s Status: %-12s Impact Analysis: %s\n" "$epic_name" "$status" "$has_impact"
        echo ""
      fi
    fi
  done
done

if [ "$found" = false ]; then
  echo "  No open high/critical risk tasks."
  echo ""
fi

# Also check epic-level risks
echo "--- Epic Risk Summary ---"
echo ""

for epic_dir in "$CLAUDE_DIR"/epics/*/; do
  [ ! -d "$epic_dir" ] && continue
  epic_name=$(basename "$epic_dir")
  [ "$epic_name" = "archived" ] && continue

  epic_file="$epic_dir/epic.md"
  [ ! -f "$epic_file" ] && continue

  risk=$(get_field "$epic_file" "risk") || true
  status=$(get_field "$epic_file" "status") || true
  [ "$status" = "closed" ] && continue

  printf "  %-25s Risk: %-10s Status: %s\n" "$epic_name" "${risk:-N/A}" "$status"
done

echo ""

# Needs impact analysis
if [ "$needs_impact" -gt 0 ]; then
  echo "--- Action Required ---"
  echo ""
  echo "  ${needs_impact} high/critical risk task(s) missing impact analysis."
  echo "  Create: .claude/epics/<name>/<task_num>-impact.md"
  echo ""
fi

# Summary
echo "--- Risk Summary ---"
echo ""
echo "  Critical: ${critical_count}"
echo "  High:     ${high_count}"
echo "  Medium:   ${medium_count}"
echo "  Low:      ${low_count}"
echo ""
echo "========================================"

exit 0

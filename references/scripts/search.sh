#!/bin/bash
set -e

get_field() {
  grep "^${2}:" "$1" 2>/dev/null | head -1 | sed "s/^${2}:[[:space:]]*//"
}

MAX_RESULTS=10

if [ -z "$1" ]; then
  echo "Usage: search.sh <query>"
  echo "  Searches PRDs, epics, and tasks for the given text."
  exit 0
fi

QUERY="$1"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Search: \"$QUERY\""
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

if [ ! -d ".claude" ]; then
  echo "No .claude/ directory found."
  exit 0
fi

grand_total=0

# --- Search PRDs ---
echo "── PRDs ─────────────────────────────────────────────────────"
prd_count=0
if [ -d ".claude/prds" ]; then
  for f in .claude/prds/*.md; do
    [ -f "$f" ] || continue
    match_count=$(grep -ic "$QUERY" "$f" 2>/dev/null || true)
    match_count=${match_count:-0}
    if [ "$match_count" -gt 0 ]; then
      prd_count=$((prd_count + 1))
      if [ "$prd_count" -le "$MAX_RESULTS" ]; then
        pn=$(get_field "$f" "name")
        pn=${pn:-$(basename "$f" .md)}
        first_match=$(grep -im 1 "$QUERY" "$f" 2>/dev/null | sed 's/^[[:space:]]*//' | head -c 70 || true)
        printf "    %-30s  (%d matches)\n" "$pn" "$match_count"
        if [ -n "$first_match" ]; then
          echo "      > $first_match"
        fi
      fi
    fi
  done
fi
if [ "$prd_count" -eq 0 ]; then
  echo "    No matches."
elif [ "$prd_count" -gt "$MAX_RESULTS" ]; then
  echo "    ... and $((prd_count - MAX_RESULTS)) more"
fi
echo "    Total: $prd_count files matched"
grand_total=$((grand_total + prd_count))

# --- Search Epics ---
echo ""
echo "── Epics ────────────────────────────────────────────────────"
epic_count=0
if [ -d ".claude/epics" ]; then
  for epic_dir in .claude/epics/*/; do
    [ -d "$epic_dir" ] || continue
    [[ "$epic_dir" == *"/archived/"* ]] && continue
    ef="${epic_dir}epic.md"
    [ -f "$ef" ] || continue
    match_count=$(grep -ic "$QUERY" "$ef" 2>/dev/null || true)
    match_count=${match_count:-0}
    if [ "$match_count" -gt 0 ]; then
      epic_count=$((epic_count + 1))
      if [ "$epic_count" -le "$MAX_RESULTS" ]; then
        en=$(get_field "$ef" "name")
        en=${en:-$(basename "$epic_dir")}
        first_match=$(grep -im 1 "$QUERY" "$ef" 2>/dev/null | sed 's/^[[:space:]]*//' | head -c 70 || true)
        printf "    %-30s  (%d matches)\n" "$en" "$match_count"
        if [ -n "$first_match" ]; then
          echo "      > $first_match"
        fi
      fi
    fi
  done
fi
if [ "$epic_count" -eq 0 ]; then
  echo "    No matches."
elif [ "$epic_count" -gt "$MAX_RESULTS" ]; then
  echo "    ... and $((epic_count - MAX_RESULTS)) more"
fi
echo "    Total: $epic_count files matched"
grand_total=$((grand_total + epic_count))

# --- Search Tasks ---
echo ""
echo "── Tasks ────────────────────────────────────────────────────"
task_count=0
if [ -d ".claude/epics" ]; then
  for epic_dir in .claude/epics/*/; do
    [ -d "$epic_dir" ] || continue
    [[ "$epic_dir" == *"/archived/"* ]] && continue
    epic_name=$(basename "$epic_dir")
    for task_file in "$epic_dir"/[0-9]*.md; do
      [[ "${task_file##*/}" =~ ^[0-9]+\.md$ ]] || continue
      [ -f "$task_file" ] || continue
      match_count=$(grep -ic "$QUERY" "$task_file" 2>/dev/null || true)
      match_count=${match_count:-0}
      if [ "$match_count" -gt 0 ]; then
        task_count=$((task_count + 1))
        if [ "$task_count" -le "$MAX_RESULTS" ]; then
          tn=$(get_field "$task_file" "name")
          task_num=$(basename "$task_file" .md)
          tn=${tn:-"${epic_name}/#${task_num}"}
          first_match=$(grep -im 1 "$QUERY" "$task_file" 2>/dev/null | sed 's/^[[:space:]]*//' | head -c 70 || true)
          printf "    %-30s  (%d matches)  [%s/#%s]\n" "$tn" "$match_count" "$epic_name" "$task_num"
          if [ -n "$first_match" ]; then
            echo "      > $first_match"
          fi
        fi
      fi
    done
  done
fi
if [ "$task_count" -eq 0 ]; then
  echo "    No matches."
elif [ "$task_count" -gt "$MAX_RESULTS" ]; then
  echo "    ... and $((task_count - MAX_RESULTS)) more"
fi
echo "    Total: $task_count files matched"
grand_total=$((grand_total + task_count))

echo ""
echo "── Total ────────────────────────────────────────────────────"
echo "    $grand_total files matched across all categories."
echo ""
exit 0

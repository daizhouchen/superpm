#!/bin/bash
# help.sh — Command reference for SuperPM

cat << 'HELP'
========================================
  SUPERPM COMMAND REFERENCE
========================================

--- Plan Phase ---

  init.sh              Initialize project structure
  validate.sh          Validate structure, frontmatter, deps

--- Structure ---

  Data model:
    .claude/prds/<name>.md              PRD files
    .claude/epics/<name>/epic.md        Epic definition
    .claude/epics/<name>/[0-9]*.md      Task files (41.md, 42.md, etc)
    .claude/sprints/sprint-<N>.md       Sprint files
    .claude/epics/<name>/updates/       Progress updates

--- Execute Phase ---

  in-progress.sh       Show active tasks and epics
  next.sh              Next tasks sorted by priority (deps met)
  blocked.sh           Tasks with unmet dependencies

--- Review Phase ---

  review-status.sh     Tasks in review, PR/MR links

--- Track Phase ---

  sprint-status.sh     Active sprint progress
  burndown.sh          Text burndown chart
  velocity.sh          Velocity across sprints
  time-tracking.sh     Time report (estimated vs actual)
    time-tracking.sh <epic>   Per-task detail for an epic

--- Risk & Quality ---

  risk-dashboard.sh    High/critical risk overview
  validate.sh          Full system validation

========================================
  QUICK START WORKFLOW
========================================

  1. bash scripts/init.sh
     -> Sets up directories, checks tools

  2. Write a PRD in .claude/prds/my-feature.md
     -> Define requirements

  3. Create epic: mkdir .claude/epics/my-feature
     Write .claude/epics/my-feature/epic.md
     Write .claude/epics/my-feature/1.md (task)

  4. Plan sprint: Write .claude/sprints/sprint-1.md
     Set sprint field in epic.md

  5. bash scripts/next.sh
     -> See what to work on

  6. bash scripts/in-progress.sh
     -> Track active work

  7. bash scripts/sprint-status.sh
     -> Monitor sprint progress

========================================
  TASK FRONTMATTER
========================================

  ---
  name: Task name
  status: open|in-progress|review|closed
  priority: P0|P1|P2|P3
  risk: low|medium|high|critical
  severity: XS|S|M|L|XL
  estimated_hours: 8
  actual_hours: 0
  depends_on: [41, 42]
  parallel: false
  conflicts_with: []
  github: https://github.com/org/repo/pull/1
  assignee: username
  ---

========================================
  TIPS
========================================

  - Use P0 sparingly — it means "drop everything"
  - Keep tasks small (XS-M severity preferred)
  - Update progress in updates/<task_num>/progress.md
  - Run validate.sh before sprint planning
  - Track time to improve future estimates
  - Review risk-dashboard.sh weekly

========================================
HELP

exit 0

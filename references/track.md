# Track — Know Where Things Stand

Tracking operations use bash scripts directly for speed and consistency. The LLM is not needed for these — just run the script and present the output.

---

## Script-First Rule

All tracking operations have a corresponding bash script. Run the script; do not reconstruct the output manually.

Set `SUPERPM_DIR` to the absolute directory containing this skill. Scripts live in its `references/scripts/` directory. Run them from the **project root** (where `.claude/` lives):

```bash
bash <skill_path>/references/scripts/<script>.sh [args]
```

---

## Project Status

**Trigger**: "what's our status", "project status", "overview"

```bash
bash "$SUPERPM_DIR/references/scripts/status.sh"
```

Shows: active epics, open issues count, recent activity, sprint progress.

---

## Standup Report

**Trigger**: "standup", "daily standup", "what did we do", "morning update"

```bash
bash "$SUPERPM_DIR/references/scripts/standup.sh"
```

Shows: what was completed recently, what's in progress, any blockers, time logged.

---

## Sprint Status

**Trigger**: "sprint status", "current sprint", "how's the sprint going"

```bash
bash "$SUPERPM_DIR/references/scripts/sprint-status.sh"
```

Shows: sprint goal, committed vs completed work, days remaining, burndown.

---

## Burndown Chart

**Trigger**: "burndown", "sprint burndown", "show the burndown"

```bash
bash "$SUPERPM_DIR/references/scripts/burndown.sh"
```

Shows: text-based burndown of remaining hours/tasks by day.

---

## Velocity Report

**Trigger**: "velocity", "how fast are we going", "team velocity"

```bash
bash "$SUPERPM_DIR/references/scripts/velocity.sh"
```

Shows: hours completed per sprint, trend, average velocity.

---

## Risk Dashboard

**Trigger**: "risks", "risk dashboard", "what's risky"

```bash
bash "$SUPERPM_DIR/references/scripts/risk-dashboard.sh"
```

Shows: high/critical risk tasks, tasks without impact analysis, overdue items.

---

## Review Status

**Trigger**: "review status", "what's in review", "PR status"

```bash
bash "$SUPERPM_DIR/references/scripts/review-status.sh"
```

Shows: tasks in review state, PR/MR links, check status.

---

## Time Tracking Report

**Trigger**: "time tracking", "how much time", "estimated vs actual"

```bash
bash "$SUPERPM_DIR/references/scripts/time-tracking.sh" [epic-name]
```

Shows: estimated vs actual hours per task, variance, by epic or overall.

---

## List Epics

**Trigger**: "list epics", "show epics", "what epics do we have"

```bash
bash "$SUPERPM_DIR/references/scripts/epic-list.sh"
```

---

## Show Epic Details

**Trigger**: "show the <name> epic", "epic details for <name>"

```bash
bash "$SUPERPM_DIR/references/scripts/epic-show.sh" <name>
```

---

## Epic Status

**Trigger**: "status of the <name> epic", "how far along is <name>"

```bash
bash "$SUPERPM_DIR/references/scripts/epic-status.sh" <name>
```

Shows: task completion breakdown, active agents, blocking issues, time budget.

---

## List PRDs

**Trigger**: "list PRDs", "what PRDs do we have", "show backlog"

```bash
bash "$SUPERPM_DIR/references/scripts/prd-list.sh"
```

---

## PRD Status

**Trigger**: "PRD status", "which PRDs are parsed", "what's in backlog"

```bash
bash "$SUPERPM_DIR/references/scripts/prd-status.sh"
```

---

## Search

**Trigger**: "search for <query>", "find issues about <topic>"

```bash
bash "$SUPERPM_DIR/references/scripts/search.sh" "<query>"
```

---

## What's In Progress

**Trigger**: "what's in progress", "what are we working on"

```bash
bash "$SUPERPM_DIR/references/scripts/in-progress.sh"
```

---

## What's Next

**Trigger**: "what should I work on next", "what's next"

```bash
bash "$SUPERPM_DIR/references/scripts/next.sh"
```

Shows highest-priority open tasks with no blocking dependencies, sorted by priority.

---

## What's Blocked

**Trigger**: "what's blocked", "any blockers"

```bash
bash "$SUPERPM_DIR/references/scripts/blocked.sh"
```

---

## Validate Project State

**Trigger**: "validate", "check project state", "is everything consistent"

```bash
bash "$SUPERPM_DIR/references/scripts/validate.sh"
```

Checks: frontmatter consistency, orphaned files, missing links, dependency integrity, quality gate compliance.

---

## When Scripts Fail

If a script fails or the output needs interpretation, step in to explain. But always run the script first.

If `.claude/` directory doesn't exist at all, the project hasn't been initialized. Direct the user to run:
```bash
bash "$SUPERPM_DIR/references/scripts/init.sh"
```

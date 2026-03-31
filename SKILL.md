---
name: superpm
description: "SuperPM - spec-driven project management with quality gates: PRD → Epic → Tasks → GitHub/GitLab Issues → Parallel Agents → Code Review → Shipped Code → Retrospective. Use this skill for anything in the software delivery lifecycle: writing a PRD ('write a PRD for X', 'let's plan X', 'scope this out'), parsing a PRD into an epic, decomposing an epic into tasks, syncing to GitHub/GitLab ('sync the X epic', 'push tasks to github'), starting work on an issue ('start working on issue N', 'let's work on issue N'), analyzing parallel work streams, code review ('review issue N', 'create PR for issue N'), running standups ('standup', 'run the standup'), checking status ('what's next', 'what's blocked', 'sprint status'), closing issues, merging an epic, or running a retrospective ('retro for X epic'). Use superpm any time the user is talking about shipping a feature, managing work, reviewing code, or tracking progress — even if they don't say 'superpm' or 'PRD'. Do NOT use for: debugging code, writing tests (unless as part of review phase), reviewing PRs unrelated to managed epics, or raw GitHub/GitLab operations with no delivery context."
---

# SuperPM - Super Project Manager for AI Agents

A spec-driven development workflow with quality gates: PRD → Epic → Tasks → Issues → Parallel Agents → Code Review → Shipped Code → Retrospective.

## Core Philosophy

Requirements live in files, not heads. Every feature starts as a PRD, becomes a technical epic, decomposes into prioritized tasks with risk assessment, gets executed by parallel agents, passes through code review with quality gates, and closes with a retrospective that captures learnings. Full traceability from idea to production.

## Core Capabilities

- **7-phase lifecycle** — Plan, Structure, Sync, Execute, Review, Track, Retro
- **Quality gates** between every phase transition
- **Provider-agnostic** — works with GitHub and GitLab
- **Priority/risk/severity** on every task
- **Sprint/milestone** support for time-boxed delivery
- **Critical path analysis** for optimal parallelization
- **Impact analysis** before execution begins
- **Time tracking** — estimated vs actual hours
- **Template system** for reusable epic/task patterns
- **Rollback procedures** when things go wrong
- **Learning loops** via retrospectives

## File Conventions

Before doing anything, read `references/conventions.md` for path standards, frontmatter schemas, provider detection, and operation rules. These apply to all phases.

## The Seven Phases

### 1. Plan — Capture requirements
**When**: User wants to define a new feature, product requirement, or scope of work.
**Read**: `references/plan.md`
**Covers**: Writing PRDs through guided brainstorming, risk assessment, converting PRDs to technical epics, impact analysis.
**Quality gate**: PRD must have measurable success criteria, explicit scope boundaries, and risk assessment before proceeding to epic.

### 2. Structure — Break it down
**When**: An epic exists and needs to be decomposed into concrete tasks.
**Read**: `references/structure.md`
**Covers**: Epic decomposition into prioritized task files with dependencies, critical path analysis, parallelization strategy, and effort calibration.
**Quality gate**: All tasks must have acceptance criteria, effort estimates, priority, and no circular dependencies.

### 3. Sync — Push to issue tracker
**When**: Local epic/tasks need to become GitHub/GitLab issues, progress needs to be posted as comments, or a bug is found.
**Read**: `references/sync.md`
**Covers**: Epic sync (epic + tasks → issues), issue sync (progress comments), milestone creation, closing issues/epics, bug reporting.
**Quality gate**: All tasks must pass structure validation before sync.

### 4. Execute — Start building
**When**: User wants to start working on one or more issues with parallel agents.
**Read**: `references/execute.md`
**Covers**: Impact analysis, parallel work stream identification, launching agents, coordinating worktrees, time tracking, rollback procedures.
**Quality gate**: Impact analysis must be reviewed before launching agents on high-risk tasks.

### 5. Review — Validate quality
**When**: Work is complete on an issue and needs review before closing.
**Read**: `references/review.md`
**Covers**: Creating PRs, automated checks (tests, lint, type-check), code review coordination, quality gate enforcement.
**Quality gate**: All automated checks must pass, PR must be reviewed before issue can close.

### 6. Track — Know where things stand
**When**: User asks for status, standup, sprint progress, what's blocked, what's next, or needs to validate state.
**Read**: `references/track.md`
**Covers**: Status, standup, sprint tracking, burndown, velocity, search, in-progress, next priority, blocked items, risk dashboard, validation.

### 7. Retro — Learn and improve
**When**: An epic is completed and merged, or a sprint ends.
**Read**: `references/retro.md`
**Covers**: Post-epic retrospective, metrics analysis (estimated vs actual effort, parallelization efficiency), learning capture, process improvements.

---

## Script-First Rule

For deterministic operations — anything that reads and reports without needing reasoning — always run the bash script directly rather than doing the work manually:

| What the user wants | Script to run |
|---|---|
| Project status | `bash references/scripts/status.sh` |
| Standup report | `bash references/scripts/standup.sh` |
| List all epics | `bash references/scripts/epic-list.sh` |
| Show epic details | `bash references/scripts/epic-show.sh <name>` |
| Epic status | `bash references/scripts/epic-status.sh <name>` |
| List PRDs | `bash references/scripts/prd-list.sh` |
| PRD status | `bash references/scripts/prd-status.sh` |
| Search issues/tasks | `bash references/scripts/search.sh <query>` |
| What's in progress | `bash references/scripts/in-progress.sh` |
| What's next | `bash references/scripts/next.sh` |
| What's blocked | `bash references/scripts/blocked.sh` |
| Sprint status | `bash references/scripts/sprint-status.sh` |
| Burndown chart | `bash references/scripts/burndown.sh` |
| Velocity report | `bash references/scripts/velocity.sh` |
| Risk dashboard | `bash references/scripts/risk-dashboard.sh` |
| Review status | `bash references/scripts/review-status.sh` |
| Time tracking | `bash references/scripts/time-tracking.sh [epic]` |
| Validate project state | `bash references/scripts/validate.sh` |

Use the LLM for work that requires reasoning: writing PRDs, analyzing parallelism, impact analysis, code review, launching agents, running retrospectives.

---

## Provider Detection

SuperPM auto-detects your Git provider. The detection logic is in `references/conventions.md`. Supported providers:
- **GitHub** — uses `gh` CLI
- **GitLab** — uses `glab` CLI

---

## Template System

SuperPM includes templates for common patterns. See `references/templates/` for:
- `api-feature.md` — REST/GraphQL API endpoint epic
- `ui-feature.md` — Frontend component/page epic
- `migration.md` — Database/data migration epic
- `integration.md` — Third-party service integration epic
- `refactor.md` — Code refactoring/tech debt epic

Use templates: "create a PRD for X using the api-feature template"

---

## Quick Reference

```
Plan a feature:     "I want to build X" or "create a PRD for X"
Use a template:     "create a PRD for X using the api-feature template"
Parse to epic:      "turn the X PRD into an epic"
Decompose:          "break down the X epic into tasks"
Sync to GitHub:     "push the X epic to GitHub"
Start an issue:     "start working on issue 42"
Review an issue:    "review issue 42" or "create PR for issue 42"
Check status:       "what's our status" / "standup"
Sprint status:      "sprint status" / "burndown"
What's next:        "what should I work on next"
Risk dashboard:     "show risks" / "risk dashboard"
Merge epic:         "merge the X epic"
Report a bug:       "found a bug in issue 42"
Run retrospective:  "retro for the X epic"
```

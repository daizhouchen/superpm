# Execute — Start Building with Parallel Agents

This phase covers impact analysis, launching parallel agents, time tracking, and rollback procedures.

---

## Impact Analysis

**Trigger**: Before starting work on a high-risk or complex issue, or when user explicitly requests impact analysis.

### When Required
- **Always required** for tasks with `risk: high` or `risk: critical`
- **Recommended** for tasks with `severity: L` or `severity: XL`
- **Optional** for low-risk, small tasks

### Process

Read the task file fully. Analyze the codebase to understand what will be affected.

Create `.claude/epics/<epic_name>/<N>-impact.md`:

```markdown
---
issue: <N>
analyzed: <run: date -u +"%Y-%m-%dT%H:%M:%SZ">
risk_level: <low|medium|high|critical>
blast_radius: <number of files/modules affected>
---

# Impact Analysis: Issue #<N>

## Summary
<one paragraph: what changes, what's at risk>

## Files Affected
| File | Change Type | Risk |
|---|---|---|
| path/to/file.ts | modify | medium |
| path/to/new.ts | create | low |

## Blast Radius
- Direct: N files modified
- Indirect: N files that import/depend on modified files
- Test coverage: N% of affected code has tests

## Breaking Changes
- [ ] API contract changes
- [ ] Database schema changes
- [ ] Configuration changes
- [ ] Dependency updates

## Rollback Plan
<!-- How to undo if things go wrong -->
1. <step>
2. <step>

## Dependencies Affected
<!-- Other features/services that might be impacted -->

## Recommendation
<proceed / proceed-with-caution / needs-discussion>
```

---

## Issue Analysis (Parallelization)

**Trigger**: User wants to understand how to parallelize work on an issue before starting.

### Preflight
- Find the local task file: check `.claude/epics/*/<N>.md` first, then search for `github:.*issues/<N>` in frontmatter.
- If not found: "❌ No local task for issue #<N>. Run a sync first."

### Process

Get issue details from tracker. Read the local task file fully. Identify independent work streams:

- Which files will be created/modified?
- Which changes can happen simultaneously without conflict?
- What are the dependencies between changes?

**Common stream patterns:**
- Database Layer: schema, migrations, models
- Service Layer: business logic, data access
- API Layer: endpoints, validation, middleware
- UI Layer: components, pages, styles
- Test Layer: unit tests, integration tests

Create `.claude/epics/<epic_name>/<N>-analysis.md`:

```markdown
---
issue: <N>
title: <title>
analyzed: <run: date -u +"%Y-%m-%dT%H:%M:%SZ">
estimated_hours: <total>
parallelization_factor: <1.0-5.0>
---

# Parallel Work Analysis: Issue #<N>

## Overview

## Parallel Streams

### Stream A: <Name>
**Scope**: 
**Files**: 
**Can Start**: immediately
**Estimated Hours**: 
**Dependencies**: none

### Stream B: <Name>
**Scope**: 
**Files**: 
**Can Start**: after Stream A
**Dependencies**: Stream A

## Coordination Points
### Shared Files
### Sequential Requirements

## Conflict Risk Assessment

## Parallelization Strategy

## Expected Timeline
- With parallel execution: <max_stream_hours>h wall time
- Without: <sum_all_hours>h
- Efficiency gain: <pct>%
```

---

## Starting an Issue

**Trigger**: User wants to begin work on a specific issue.

### Preflight
1. Verify issue exists and is open.
2. Find local task file.
3. Check for analysis file — if missing, run analysis first.
4. **If task is high/critical risk**: check for impact analysis. If missing, run it and present to user for confirmation before proceeding.
5. Verify epic worktree exists — if not: "❌ No worktree. Sync the epic first."

### Process

**Step 1 — Read the analysis**, identify which streams can start immediately vs. which have dependencies.

**Step 2 — Start time tracking:**
```bash
mkdir -p .claude/epics/<epic>/updates/<N>
current_date=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
```

Create `.claude/epics/<epic>/updates/<N>/progress.md`:
```markdown
---
issue: <N>
started: <datetime>
last_sync: <datetime>
completion: 0%
hours_logged: 0
---
## Time Log
| Date | Hours | Work Done |
|---|---|---|
| <date> | 0 | Started |
```

Create stream files for each stream.

**Step 3 — Launch parallel agents** for each stream that can start immediately:

```yaml
Agent:
  description: "Issue #<N> Stream <X>"
  subagent_type: "general-purpose"
  prompt: |
    You are working on Issue #<N> in the epic worktree at: ../epic-<name>/
    
    Your stream: <stream_name>
    Your scope — files to modify: <file_patterns>
    Work to complete: <stream_description>
    
    Instructions:
    1. Read full task from: .claude/epics/<epic>/<N>.md
    2. Read analysis from: .claude/epics/<epic>/<N>-analysis.md
    3. Work ONLY in your assigned files
    4. Commit frequently: "Issue #<N>: <specific change>"
    5. Update progress in: .claude/epics/<epic>/updates/<N>/stream-<X>.md
    6. If you need to touch files outside your scope, note it in your progress file and wait
    7. Never use --force on git operations
    8. When done, run relevant tests for your changes
    9. Log time spent in your stream file
    
    Complete your stream's work and mark status: completed when done.
```

Streams with unmet dependencies are queued — launch them as their dependencies complete.

**Step 4 — Assign on issue tracker:**
```bash
# GitHub
gh issue edit <N> --add-assignee @me --add-label "in-progress"
# GitLab
glab issue update <N> --label "in-progress"
```

**Step 5 — Create execution status file** at `.claude/epics/<epic>/updates/<N>/execution.md`:
```markdown
## Active Streams
- Stream A: <name> — Started <time>
- Stream B: <name> — Started <time>

## Queued
- Stream C: <name> — Waiting on Stream A

## Completed
(none yet)

## Time Budget
- Estimated: <N>h
- Logged: 0h
- Remaining: <N>h
```

**Output:**
```
✅ Started work on issue #<N>
  Risk: <level> | Priority: <P0-P3>

Launched N agents:
  Stream A: <name> ✓ Started
  Stream B: <name> ✓ Started
  Stream C: <name> ⏸ Waiting (depends on A)

Time budget: <estimated>h
Monitor: .claude/epics/<epic>/updates/<N>/
Sync updates: "sync issue <N>"
```

---

## Starting a Full Epic

**Trigger**: User wants to launch parallel agents across all ready issues in an epic at once.

### Preflight
- Verify `.claude/epics/<name>/epic.md` exists and has been synced.
- Check for uncommitted changes — block if dirty.
- Verify epic branch exists.

### Process

**Step 1 — Read all task files.** Parse frontmatter for `status`, `depends_on`, `parallel`, `priority`.

**Step 2 — Categorize tasks:**
- Ready: status=open, no unmet depends_on, sorted by priority (P0 first)
- Blocked: has unmet depends_on
- In Progress: already has execution file
- Complete: status=closed

**Step 3 — Run impact analysis** for any ready high-risk tasks that don't have one yet.

**Step 4 — Analyze any ready tasks** that don't have an analysis file yet.

**Step 5 — Launch agents** for all ready tasks, prioritizing P0/P1 tasks first. Follow per-issue agent launch pattern.

**Step 6 — Create/update** execution-status.md for the epic.

**Step 7 — As agents complete**, check if blocked issues are now unblocked and launch those.

---

## Agent Coordination Rules

When multiple agents work in the same worktree simultaneously:

- Each agent works only on files in its assigned stream scope.
- Agents commit frequently with `Issue #<N>: <description>` format.
- Before modifying a shared file, check `git status <file>` — if another agent has it modified, wait and pull first.
- Agents sync via commits: `git pull --rebase origin epic/<name>` before starting new file work.
- Conflicts are never auto-resolved — agents report them and pause.
- No `--force` flags ever.
- Shared files (types, config, package.json) are handled by one designated stream; others pull after that commit.

---

## Rollback Procedures

If an agent fails or produces broken code:

**Single stream rollback:**
```bash
# Find the commit before the stream started
git log --oneline epic/<name> | grep "Issue #<N>"
# Revert specific commits
git revert <commit_hash> --no-edit
```

**Full issue rollback:**
```bash
# Revert all commits for an issue
git log --oneline --grep="Issue #<N>" epic/<name> | awk '{print $1}' | xargs -I{} git revert {} --no-edit
```

**Epic rollback** (nuclear option — confirm with user first):
```bash
# Reset to before epic work began
git log --oneline epic/<name> | tail -1  # find the base
# Better: create a new branch from main and cherry-pick good commits
```

---

## Time Tracking

Update time logs after each work session:

```bash
# In progress.md, append to Time Log table:
echo "| $(date -u +%Y-%m-%d) | <hours> | <description> |" >> .claude/epics/<epic>/updates/<N>/progress.md

# Update hours_logged in frontmatter
current=$(grep "^hours_logged:" progress.md | sed 's/^hours_logged: *//')
new=$((current + hours))
sed -i.bak "/^hours_logged:/c\\hours_logged: $new" progress.md
rm progress.md.bak
```

Also update the epic-level time-log.md when tasks complete.

# Structure — Break Down an Epic

This phase converts a technical epic into concrete, prioritized task files with dependency analysis, critical path identification, and parallelization strategy.

---

## Epic Decomposition

**Trigger**: User wants to break an epic into actionable tasks.

### Preflight
- Verify `.claude/epics/<name>/epic.md` exists with valid frontmatter.
- If numbered task files (001.md, 002.md...) already exist in the epic directory, list them and confirm deletion before recreating.
- If epic status is "completed", warn the user before proceeding.
- **Quality gate**: Verify epic has Impact Analysis and Architecture Decisions sections filled. If missing, warn and suggest completing them first.

### Process

Read the epic fully. Analyze for parallelism — which pieces of work can happen simultaneously without file conflicts?

**Task types to consider:**
- Setup: environment, scaffolding, dependencies
- Data: models, schemas, migrations
- API: endpoints, services, integration
- UI: components, pages, styling
- Tests: unit, integration, e2e
- Docs: README, API docs, changelogs

**Priority assignment for each task:**
- P0: On the critical path, blocks other tasks
- P1: Important for sprint goal, has dependents
- P2: Planned work, can be deferred if needed
- P3: Nice-to-have, polish, optimization

**Parallelization strategy by epic size:**
- Small (<5 tasks): create sequentially
- Medium (5–10 tasks): batch into 2–3 groups, spawn parallel Task agents
- Large (>10 tasks): analyze dependencies first, launch parallel agents (max 5 concurrent), create dependent tasks after prerequisites

For parallel creation, use the Agent tool:
```yaml
Agent:
  description: "Create task files batch N"
  subagent_type: "general-purpose"
  prompt: |
    Create task files for epic: <name>
    Tasks to create: [list 3-4 tasks]
    Save to: .claude/epics/<name>/001.md, 002.md, etc.
    Follow the task file format exactly.
    Return: list of files created.
```

### Task File Format

```markdown
---
name: <Task Title>
status: open
created: <run: date -u +"%Y-%m-%dT%H:%M:%SZ">
updated: <same as created>
github: (will be set on sync)
depends_on: []
parallel: true
conflicts_with: []
priority: <P0|P1|P2|P3>
risk: <low|medium|high>
severity: <XS|S|M|L|XL>
estimated_hours: <N>
actual_hours: 0
assignee: ""
---

# Task: <Task Title>

## Description

## Acceptance Criteria
- [ ]

## Technical Details

## Files to Modify
<!-- List specific files/patterns this task will touch -->

## Dependencies

## Effort Estimate
- Size: XS/S/M/L/XL
- Hours: N
- Confidence: low/medium/high

## Definition of Done
- [ ] Code implemented
- [ ] Tests written and passing
- [ ] Code reviewed (PR approved)
- [ ] No regressions in existing tests
```

**Numbering**: sequential 001.md, 002.md, etc. Tasks are renamed to issue numbers after sync — do not hard-code dependencies by filename, use the `depends_on` array.

### Critical Path Analysis

After creating all tasks, identify the critical path — the longest chain of dependent tasks that determines minimum completion time:

```
Critical Path: Task A (2h) → Task D (4h) → Task G (3h) = 9h minimum
Parallel Paths:
  Path 1: Task B (3h) + Task E (2h) = 5h
  Path 2: Task C (1h) + Task F (3h) = 4h
  
Total effort: 15h
Wall-clock with parallelization: 9h
Efficiency gain: 40%
```

Append this analysis to the epic's task summary.

### After Creating All Tasks

Append a summary to the epic file:

```markdown
## Tasks Created
- [ ] 001.md - <Title> [P<N>] (parallel: true/false, est: Nh)
- [ ] 002.md - <Title> [P<N>] (parallel: true/false, est: Nh)

## Critical Path
<task chain with total hours>

## Summary
Total tasks: N
Parallel tasks: N
Sequential tasks: N
Estimated total effort: N hours
Estimated wall-clock: N hours (with parallelization)
Priority breakdown: P0=N, P1=N, P2=N, P3=N
Risk breakdown: high=N, medium=N, low=N
```

**Quality gate before proceeding:**
- [ ] All tasks have acceptance criteria (not empty)
- [ ] All tasks have effort estimates
- [ ] All tasks have priority assigned
- [ ] No circular dependencies
- [ ] Critical path identified
- [ ] Total effort aligns with epic estimate (±30%)

**After completion**: Confirm "✅ Created N tasks for epic: <name>" and suggest: "Ready to push to GitHub? Say: sync the <name> epic"

---

## Dependency Rules
- `depends_on` lists task numbers that must complete before this task can start.
- `parallel: true` means the task can run concurrently with others it doesn't conflict with.
- `conflicts_with` lists tasks that touch the same files — these cannot run in parallel.
- Circular dependencies are an error — check before finalizing.
- Tasks with `priority: P0` should have minimal dependencies.

---

## Effort Calibration

Use these rough guides for sizing:
| Size | Hours | Description |
|---|---|---|
| XS | 0.5–1h | Config change, small fix, copy update |
| S | 1–3h | Single function/component, simple test |
| M | 3–8h | Feature slice, API endpoint + tests |
| L | 8–16h | Complex feature, multiple components |
| XL | 16–40h | Major subsystem, should probably be split |

If any task is XL, consider splitting it into smaller tasks.

# Retro — Learn and Improve

This phase captures learnings from completed epics, analyzes metrics, and identifies process improvements. Every completed epic should have a retrospective.

---

## When to Run a Retrospective

- After an epic is merged and all issues are closed
- After a sprint ends (sprint retrospective)
- When user explicitly requests: "retro for X epic"

---

## Epic Retrospective

**Trigger**: User wants to run a retrospective for a completed epic.

### Preflight
- Verify `.claude/epics/<name>/epic.md` (or `archived/<name>/epic.md`) exists with status `completed`.
- Gather all task files, time logs, and execution data.

### Process

**Step 1 — Gather metrics automatically:**

```bash
epic_dir=".claude/epics/<name>"
[ ! -d "$epic_dir" ] && epic_dir=".claude/epics/archived/<name>"

# Task counts
total_tasks=$(ls "$epic_dir"/[0-9]*.md 2>/dev/null | wc -l)

# Time data
estimated_total=$(grep "^estimated_hours:" "$epic_dir/epic.md" | sed 's/^estimated_hours: *//')
actual_total=$(grep "^actual_hours:" "$epic_dir/epic.md" | sed 's/^actual_hours: *//')

# Per-task breakdown
for task_file in "$epic_dir"/[0-9]*.md; do
  task_name=$(grep "^name:" "$task_file" | head -1 | sed 's/^name: *//')
  est=$(grep "^estimated_hours:" "$task_file" | sed 's/^estimated_hours: *//')
  act=$(grep "^actual_hours:" "$task_file" | sed 's/^actual_hours: *//')
  echo "$task_name: estimated=${est}h, actual=${act}h"
done
```

**Step 2 — Analyze metrics (LLM reasoning):**

Calculate:
- **Estimation accuracy**: actual/estimated ratio per task and overall
- **Parallelization efficiency**: wall-clock time vs total effort
- **Scope changes**: tasks added/removed after initial decomposition
- **Bug rate**: number of bug issues created during epic
- **Risk prediction accuracy**: did high-risk items actually cause problems?

**Step 3 — Conduct retrospective discussion with user:**

Ask (adapt based on context):
- What went well that we should keep doing?
- What was frustrating or slow?
- Were there any surprises (positive or negative)?
- What would you do differently next time?
- Any process improvements to try?

**Step 4 — Write retrospective file:**

Create `.claude/epics/<name>/retro.md` (or `archived/<name>/retro.md`):

```markdown
---
epic: <name>
completed: <run: date -u +"%Y-%m-%dT%H:%M:%SZ">
participants: [user, superpm]
---

# Retrospective: <epic-name>

## Metrics

### Time
| Metric | Value |
|---|---|
| Estimated effort | <N>h |
| Actual effort | <N>h |
| Variance | <+/-N%> |
| Wall-clock time | <N>h |
| Parallelization efficiency | <N%> |

### Task Breakdown
| Task | Estimated | Actual | Variance |
|---|---|---|---|
| <task 1> | <N>h | <N>h | <+/-N%> |

### Quality
| Metric | Value |
|---|---|
| Total tasks | <N> |
| Bugs found during dev | <N> |
| Bug rate | <N%> |
| Tasks requiring rework | <N> |

### Risk
| Predicted Risk | Actual Outcome |
|---|---|
| <risk item> | <what happened> |

## What Went Well
- <item>

## What Could Be Improved
- <item>

## Surprises
- <item>

## Action Items
<!-- Concrete process improvements for future epics -->
- [ ] <action>

## Estimation Calibration Notes
<!-- Patterns noticed in estimation accuracy -->
- <pattern>
```

**Step 5 — Extract reusable learnings:**

If the retrospective reveals patterns that should inform future work:
- Estimation calibration notes (e.g., "UI tasks consistently take 1.5x estimate")
- Process improvements to apply
- Template updates if a common pattern emerged

Present these to the user and suggest saving them.

---

## Sprint Retrospective

**Trigger**: A sprint ends, or user requests "sprint retro".

### Process

1. Read the sprint file: `.claude/sprints/sprint-<N>.md`
2. Gather all tasks that were part of this sprint
3. Calculate sprint metrics:
   - Velocity (hours/points completed)
   - Commitment accuracy (committed vs completed)
   - Carryover (tasks not completed)
4. Run the same retrospective discussion as epic retro
5. Create a retro section in the sprint file

---

## Metrics Over Time

If multiple retrospectives exist, provide trend analysis:
- Is estimation accuracy improving?
- Is velocity stable/increasing?
- Are bug rates decreasing?
- Are the same problems recurring?

```bash
# Quick trend from archived retros
for retro in .claude/epics/archived/*/retro.md; do
  epic=$(grep "^epic:" "$retro" | sed 's/^epic: *//')
  # Extract key metrics...
done
```

---

## Output

After completing a retrospective:

```
✅ Retrospective completed for epic: <name>
  Saved to: .claude/epics/<name>/retro.md

  Key Metrics:
    Time: <actual>h vs <estimated>h (<variance>%)
    Bug rate: <N%>
    Parallelization efficiency: <N%>

  Top Action Items:
    1. <action>
    2. <action>
```

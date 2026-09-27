# Sync — Push to Issue Tracker & Track Progress

This phase covers pushing local epics/tasks to GitHub or GitLab as issues, syncing progress as comments, and closing issues when work is done. Provider-agnostic — auto-detects GitHub vs GitLab.

---

## Provider Setup

At the start of any sync operation, detect the provider:

```bash
remote_url=$(git remote get-url origin 2>/dev/null || echo "")
if [[ "$remote_url" == *"github.com"* ]]; then
  PROVIDER="github"; CLI="gh"
elif [[ "$remote_url" == *"gitlab"* ]]; then
  PROVIDER="gitlab"; CLI="glab"
else
  echo "Unknown Git provider; determine the intended provider before remote operations." >&2
  exit 1
fi
REPO=$(echo "$remote_url" | sed 's|.*[:/]\([^/]*/[^/]*\)\.git$|\1|' | sed 's|.*[:/]\([^/]*/[^/]*\)$|\1|')
```

---

## Target Repository and Authorization

Before remote writes, verify the current repository and its origin match the intended project. Git author names do not establish repository ownership. Do not replace remotes automatically. Planning, status, and local review do not authorize remote issue/comment/merge operations.

Use only the requested phase. On authentication or network failure, preserve local work and report the error. For an uncertain create result, inspect remote state before retrying to avoid duplicates.

---

## Epic Sync — Push Epic + Tasks to Issue Tracker

**Trigger**: User wants to push a local epic and its tasks to GitHub/GitLab as issues.

### Preflight
- Verify `.claude/epics/<name>/epic.md` exists.
- Verify numbered task files exist — if none: "❌ No tasks to sync. Decompose the epic first."
- **Quality gate**: Run structure validation — all tasks must have acceptance criteria, estimates, priority. List failures if any.

### Process

**Step 1 — Create labels (if they don't exist):**

```bash
if [ "$PROVIDER" = "github" ]; then
  gh label create "epic" --color "0E8A16" --description "Epic issue" --force 2>/dev/null
  gh label create "task" --color "1D76DB" --description "Task within an epic" --force 2>/dev/null
  gh label create "epic:$name" --color "C5DEF5" --force 2>/dev/null
  for p in P0 P1 P2 P3; do
    gh label create "$p" --color "$([ $p = P0 ] && echo 'B60205' || [ $p = P1 ] && echo 'D93F0B' || [ $p = P2 ] && echo 'FBCA04' || echo '0E8A16')" --force 2>/dev/null
  done
elif [ "$PROVIDER" = "gitlab" ]; then
  glab label create "epic" --color "#0E8A16" 2>/dev/null
  glab label create "task" --color "#1D76DB" 2>/dev/null
  glab label create "epic:$name" --color "#C5DEF5" 2>/dev/null
fi
```

**Step 2 — Create epic issue:**

Strip frontmatter from epic.md, then:
```bash
sed '1,/^---$/d; 1,/^---$/d' .claude/epics/<name>/epic.md > /tmp/epic-body.md

if [ "$PROVIDER" = "github" ]; then
  epic_url=$(gh issue create \
    --repo "$REPO" \
    --title "Epic: <name>" \
    --body-file /tmp/epic-body.md \
    --label "epic,epic:<name>,feature")
  epic_number="${epic_url##*/}"
elif [ "$PROVIDER" = "gitlab" ]; then
  epic_number=$(glab issue create \
    --title "Epic: <name>" \
    --description "$(cat /tmp/epic-body.md)" \
    --label "epic,epic:<name>,feature" 2>&1 | grep -oE '[0-9]+' | head -1)
fi
```

**Step 3 — Create milestone (optional, if sprint is assigned):**

```bash
sprint=$(grep "^sprint:" .claude/epics/<name>/epic.md | head -1 | sed 's/^sprint: *//')
if [ -n "$sprint" ] && [ "$sprint" != "(will be set when assigned)" ]; then
  if [ "$PROVIDER" = "github" ]; then
    gh api repos/$REPO/milestones -f title="Sprint $sprint" 2>/dev/null
  elif [ "$PROVIDER" = "gitlab" ]; then
    glab milestone create --title "Sprint $sprint" 2>/dev/null
  fi
fi
```

**Step 4 — Create task issues:**

For <5 tasks: create sequentially.
For ≥5 tasks: use parallel Agent tool (3-4 tasks per batch).

Per task:
```bash
sed '1,/^---$/d; 1,/^---$/d' <task_file> > /tmp/task-body.md
task_priority=$(grep "^priority:" <task_file> | head -1 | sed 's/^priority: *//')

if [ "$PROVIDER" = "github" ]; then
  task_url=$(gh issue create \
    --repo "$REPO" \
    --title "<task_name>" \
    --body-file /tmp/task-body.md \
    --label "task,epic:<name>,$task_priority")
  task_number="${task_url##*/}"
  
  # Link as sub-issue if extension available
  if gh extension list 2>/dev/null | grep -q "yahsan2/gh-sub-issue"; then
    gh sub-issue add "$epic_number" --issue "$task_number" --repo "$REPO" 2>/dev/null
  fi
elif [ "$PROVIDER" = "gitlab" ]; then
  task_number=$(glab issue create \
    --title "<task_name>" \
    --description "$(cat /tmp/task-body.md)" \
    --label "task,epic:<name>,$task_priority" 2>&1 | grep -oE '[0-9]+' | head -1)
fi
```

**Step 5 — Rename task files and update references:**

After all issues are created, rename `001.md` → `<issue_number>.md` and update all `depends_on`/`conflicts_with` arrays to use real issue numbers.

```bash
# Build old→new mapping, then for each task file:
sed -i.bak "s/\b001\b/<new_num_1>/g" <file>  # repeat for each mapping
mv 001.md <new_num>.md
rm <file>.bak
```

**Step 6 — Update frontmatter:**
```bash
current_date=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
# Update github: and updated: fields in epic.md and each task file
if [ "$PROVIDER" = "github" ]; then
  github_url="https://github.com/$REPO/issues/<number>"
else
  github_url="https://gitlab.com/$REPO/-/issues/<number>"
fi
sed -i.bak "/^github:/c\\github: $github_url" <file>
sed -i.bak "/^updated:/c\\updated: $current_date" <file>
rm <file>.bak
```

**Step 7 — Create worktree for the epic:**
```bash
git checkout main && git pull origin main
git worktree add ../epic-<name> -b epic/<name>
```

**Step 8 — Create github-mapping.md:**
```markdown
# Issue Mapping

Provider: <github|gitlab>
Epic: #<N> - <url>

## Tasks
| Local File | Issue # | Title | Priority | URL |
|---|---|---|---|---|
| <N>.md | #<N> | <title> | P<N> | <url> |

Synced: <datetime>
```

**Output:**
```
✅ Synced epic <name> to <GitHub|GitLab>
  Epic: #<N>
  Tasks: N issues created
  Labels: epic, task, epic:<name>, P0-P3
  Worktree: ../epic-<name>
  Next: "start working on issue <N>" or "start the <name> epic"
```

---

## Issue Sync — Post Progress to Issue Tracker

**Trigger**: User wants to sync local development progress to an issue as a comment.

### Preflight
- Verify issue exists: `$CLI issue view <N> --json state` (or equivalent)
- Check `.claude/epics/*/updates/<N>/` exists with a `progress.md` file.
- Check `last_sync` in progress.md — if synced <5 minutes ago, confirm before proceeding.

### Process

Gather updates from `.claude/epics/<epic>/updates/<N>/` (progress.md, stream files).

Format and post a comment:
```bash
if [ "$PROVIDER" = "github" ]; then
  gh issue comment <N> --body-file /tmp/update-comment.md
elif [ "$PROVIDER" = "gitlab" ]; then
  glab issue note <N> --message "$(cat /tmp/update-comment.md)"
fi
```

Comment format:
```markdown
## Progress Update - <date>

### Completed Work
### In Progress
### Technical Notes
### Acceptance Criteria Status
### Next Steps
### Blockers
### Time Logged: <N>h (total: <N>h / <estimated>h)

---
*Progress: N% | Synced at <timestamp>*
```

After posting: update `last_sync` in progress.md, update `updated` in the task file.

---

## Closing an Issue

**Trigger**: User marks a task complete.

### Process

1. Find the local task file (`.claude/epics/*/<N>.md`).
2. **Quality gate**: Verify all acceptance criteria are checked. If not, list unchecked items and confirm with user.
3. Update frontmatter: `status: closed`, `updated: <now>`, `actual_hours: <logged>`.
4. Post completion comment and close:
```bash
if [ "$PROVIDER" = "github" ]; then
  echo "✅ Task completed — all acceptance criteria met. Time: <actual>h (estimated: <estimated>h)" | gh issue comment <N> --body-file -
  gh issue close <N>
elif [ "$PROVIDER" = "gitlab" ]; then
  glab issue note <N> --message "✅ Task completed — all acceptance criteria met."
  glab issue close <N>
fi
```
5. Update epic progress: `progress = closed_tasks / total_tasks * 100`
6. Update time-log.md with actual hours.

---

## Merging an Epic

**Trigger**: User wants to merge a completed epic back to main.

### Preflight
- Verify worktree `../epic-<name>` exists.
- Check for uncommitted changes in the worktree — block if dirty.
- Warn if any task issues are still open.
- **Quality gate**: All tasks must be closed. All PRs must be merged.

### Process

```bash
# From worktree: run project tests if detectable
cd ../epic-<name>
# detect and run: npm test / pytest / cargo test / go test / etc.

# From main repo:
git checkout main && git pull origin main
git merge epic/<name> --no-ff -m "Merge epic: <name>"
git push origin main

# Cleanup
git worktree remove ../epic-<name>
git branch -d epic/<name>
git push origin --delete epic/<name>

# Archive
mkdir -p .claude/epics/archived/
mv .claude/epics/<name> .claude/epics/archived/

# Close GitHub/GitLab epic issue
epic_issue=$(grep 'github:' .claude/epics/archived/<name>/epic.md | grep -oE '[0-9]+$')
$CLI issue close $epic_issue -c "Epic completed and merged to main"
```

Update epic.md frontmatter: `status: completed`.

**After merge**: Suggest "Ready for retrospective? Say: retro for the <name> epic"

---

## Reporting a Bug Against a Completed Issue

**Trigger**: User requests a local bug task or remote bug report for a managed issue. A discovered bug alone does not authorize creating a remote issue.

### Process

**Step 1 — Read the original issue for context:**
```bash
$CLI issue view <original_N> --json title,body,labels
```

**Step 2 — Create a local bug task file:**

```markdown
---
name: "Bug: <short description>"
status: open
created: <run: date -u +"%Y-%m-%dT%H:%M:%SZ">
updated: <same>
github: (will be set on sync)
depends_on: []
parallel: false
conflicts_with: []
priority: <P1 for regressions, P2 for new bugs>
risk: <medium for regressions, low for cosmetic>
severity: <based on impact>
estimated_hours: <N>
actual_hours: 0
assignee: ""
bug_for: <original_N>
---

# Bug: <short description>

## Context
Found while working on / testing issue #<original_N>: <original title>

## Description

## Steps to Reproduce

## Expected vs Actual
- Expected:
- Actual:

## Acceptance Criteria
- [ ] Bug is fixed
- [ ] Original issue #<original_N> behaviour is unaffected
- [ ] Regression test added

## Effort Estimate
- Size: XS/S
```

Save to `.claude/epics/<same_epic_as_original>/bug-<original_N>-<slug>.md`

**Step 3 — Create a linked issue only when remote reporting is authorized:**
```bash
$CLI issue create --title "Bug: <description>" --body "Fixes / follow-up to #<original_N>..." --label "bug,epic:<name>"
```

**Step 4 — Update** the local file with the issue number and rename.

**Output:**
```
✅ Bug issue created: #<new_N> — "Bug: <short description>"
  Linked to: #<original_N>
  Priority: <P1|P2>
  Epic: <epic_name>
  Start fixing: "start working on issue <new_N>"
```

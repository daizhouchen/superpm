# Conventions — File Formats, Paths, Provider Detection & Rules

Read this before doing any file operations across all phases.

---

## Directory Structure

```
.claude/
├── prds/
│   └── <feature-name>.md          # Product requirement documents
├── epics/
│   ├── <feature-name>/
│   │   ├── epic.md                # Technical epic
│   │   ├── <N>.md                 # Task files (named by issue number after sync)
│   │   ├── <N>-analysis.md        # Parallel work stream analysis
│   │   ├── <N>-impact.md          # Impact analysis (blast radius)
│   │   ├── github-mapping.md      # Issue number → URL mapping
│   │   ├── execution-status.md    # Active agents tracker
│   │   ├── time-log.md            # Actual time spent per task
│   │   ├── retro.md               # Post-epic retrospective
│   │   └── updates/
│   │       └── <issue_N>/
│   │           ├── stream-A.md    # Per-agent progress
│   │           ├── progress.md    # Overall issue progress
│   │           └── execution.md   # Execution state
│   └── archived/
│       └── <feature-name>/        # Completed epics (with retro)
├── sprints/
│   └── sprint-<N>.md              # Sprint definition and tracking
├── templates/
│   └── <template-name>.md         # Reusable epic/task templates
└── context/                       # Project context docs
```

---

## Provider Detection

SuperPM auto-detects the Git provider from the remote URL. Run this at the start of any sync/issue operation:

```bash
remote_url=$(git remote get-url origin 2>/dev/null || echo "")
if [[ "$remote_url" == *"github.com"* ]]; then
  PROVIDER="github"
  CLI="gh"
elif [[ "$remote_url" == *"gitlab"* ]]; then
  PROVIDER="gitlab"
  CLI="glab"
else
  echo "Unknown Git provider; determine the intended provider before remote operations." >&2
  exit 1
fi
REPO=$(echo "$remote_url" | sed 's|.*[:/]\([^/]*/[^/]*\)\.git$|\1|' | sed 's|.*[:/]\([^/]*/[^/]*\)$|\1|')
```

### Provider-Specific Commands

| Operation | GitHub (`gh`) | GitLab (`glab`) |
|---|---|---|
| Create issue | `gh issue create --repo "$REPO" --title "T" --body-file f` | `glab issue create --title "T" --description "$(cat f)"` |
| View issue | `gh issue view N --json state,title,body` | `glab issue view N` |
| Close issue | `gh issue close N` | `glab issue close N` |
| Comment | `gh issue comment N --body-file f` | `glab issue note N --message "$(cat f)"` |
| Create label | `gh label create "name" --color "hex"` | `glab label create "name" --color "#hex"` |
| Create PR | `gh pr create --title "T" --body-file f` | `glab mr create --title "T" --description "$(cat f)"` |
| View PR | `gh pr view N` | `glab mr view N` |
| PR checks | `gh pr checks N` | `glab ci status` |
| Create milestone | `gh api repos/$REPO/milestones -f title="T"` | `glab milestone create --title "T"` |

---

## Target Repository and Authorization

Before remote writes, verify the current repository and its origin match the intended project. Git author names do not establish repository ownership. Do not replace remotes automatically. Planning, status, and local review do not authorize remote issue/comment/merge operations.

Use only the requested phase. On authentication or network failure, preserve local work and report the error. For an uncertain create result, inspect remote state before retrying to avoid duplicates.

---

## Frontmatter Schemas

### PRD (.claude/prds/<name>.md)
```yaml
---
name: <feature-name>        # kebab-case, matches filename
description: <one-liner>    # used in lists and summaries
status: backlog | active | completed
priority: P0 | P1 | P2 | P3   # P0=critical, P3=nice-to-have
risk: low | medium | high | critical
created: <ISO 8601>         # date -u +"%Y-%m-%dT%H:%M:%SZ"
updated: <ISO 8601>
---
```

### Epic (.claude/epics/<name>/epic.md)
```yaml
---
name: <feature-name>
status: backlog | in-progress | review | completed
created: <ISO 8601>
updated: <ISO 8601>
progress: 0%                # recalculated when tasks close
prd: .claude/prds/<name>.md
github: <url>               # set on sync (or gitlab:)
sprint: <sprint-number>     # optional, links to sprint file
priority: P0 | P1 | P2 | P3
risk: low | medium | high | critical
estimated_hours: <N>        # sum of task estimates
actual_hours: 0             # sum of actual time logged
---
```

### Task (.claude/epics/<name>/<N>.md)
```yaml
---
name: <Task Title>
status: open | in-progress | review | closed
created: <ISO 8601>
updated: <ISO 8601>
github: <url>               # set on sync
depends_on: []              # issue numbers this must wait for
parallel: true              # can run concurrently with non-conflicting tasks
conflicts_with: []          # issue numbers that touch the same files
priority: P0 | P1 | P2 | P3
risk: low | medium | high | critical
severity: XS | S | M | L | XL   # effort/complexity size
estimated_hours: <N>
actual_hours: 0
assignee: ""                # agent or person assigned
---
```

### Sprint (.claude/sprints/sprint-<N>.md)
```yaml
---
number: <N>
name: <sprint name>
status: planning | active | completed
start_date: <ISO 8601>
end_date: <ISO 8601>
goal: <sprint goal one-liner>
capacity_hours: <N>         # total available hours
committed_hours: <N>        # sum of task estimates
velocity: 0                 # story points/hours completed (updated at end)
---
```

### Progress (.claude/epics/<name>/updates/<N>/progress.md)
```yaml
---
issue: <N>
started: <ISO 8601>
last_sync: <ISO 8601>
completion: 0%
hours_logged: 0
---
```

### Time Log (.claude/epics/<name>/time-log.md)
```yaml
---
epic: <name>
total_estimated: <N>h
total_actual: <N>h
variance: +N% | -N%
---
```

### Retrospective (.claude/epics/<name>/retro.md)
```yaml
---
epic: <name>
completed: <ISO 8601>
participants: []
---
```

---

## Datetime Rule

Always get real current datetime from the system — never use placeholder text:
```bash
date -u +"%Y-%m-%dT%H:%M:%SZ"
```

---

## Frontmatter Update Pattern

When updating a single frontmatter field in an existing file:
```bash
sed -i.bak "/^<field>:/c\\<field>: <value>" <file>
rm <file>.bak
```

When stripping frontmatter to get body content for issue tracker:
```bash
sed '1,/^---$/d; 1,/^---$/d' <file> > /tmp/body.md
```

---

## Priority Levels

| Level | Meaning | SLA |
|---|---|---|
| P0 | Critical — blocks release or causes outage | Must start immediately |
| P1 | High — important for current sprint goal | Start within 1 day |
| P2 | Medium — planned work, not time-sensitive | Start within sprint |
| P3 | Low — nice-to-have, backlog filler | No SLA |

---

## Risk Levels

| Level | Meaning | Action |
|---|---|---|
| Critical | Could cause data loss, security breach, or outage | Requires impact analysis + rollback plan before execution |
| High | Significant blast radius, complex dependencies | Requires impact analysis before execution |
| Medium | Moderate scope, known patterns | Standard review process |
| Low | Isolated change, well-understood | Fast-track review |

---

## Quality Gates

Phase transitions require these checks:

| Transition | Gate |
|---|---|
| Plan → Structure | PRD has measurable success criteria, scope boundaries, risk assessment |
| Structure → Sync | All tasks have acceptance criteria, estimates, priority; no circular deps |
| Sync → Execute | Tasks synced to issue tracker, worktree created |
| Execute → Review | All streams completed, tests pass locally |
| Review → Close | PR approved, all CI checks pass, no unresolved comments |
| Close → Retro | Epic fully merged, all issues closed |

---

## Git / Worktree Conventions

- One branch per epic: `epic/<name>`
- Worktrees live at `../epic-<name>/` (sibling to project root)
- Always start branches from an up-to-date main:
  ```bash
  git checkout main && git pull origin main
  git worktree add ../epic-<name> -b epic/<name>
  ```
- Commit format inside epics: `Issue #<N>: <description>`
- Never use `--force` in any git operation

---

## Naming Conventions

- Feature names: kebab-case, lowercase, letters/numbers/hyphens, starts with a letter
- Task files before sync: `001.md`, `002.md`, ... (sequential)
- Task files after sync: renamed to issue number (e.g., `1234.md`)
- Labels applied on sync:
  - GitHub: `epic`, `epic:<name>`, `feature` (for epics); `task`, `epic:<name>`, `P<N>` (for tasks)
  - GitLab: same labels via `glab`

---

## Epic Progress Calculation

```bash
total=$(ls .claude/epics/<name>/[0-9]*.md 2>/dev/null | wc -l)
closed=$(grep -l '^status: closed' .claude/epics/<name>/[0-9]*.md 2>/dev/null | wc -l)
progress=$((closed * 100 / total))
```

Update epic frontmatter when any task closes.

---

## Authentication

Don't pre-check authentication. Run the CLI command and handle failure:
```bash
$CLI <command> || echo "❌ $CLI failed. Run: $CLI auth login"
```

---

## Getting Issue Numbers
```bash
# From a task file's github field:
grep 'github:' <file> | grep -oE '[0-9]+$'
```

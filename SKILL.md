---
name: superpm
description: Manage file-based PRDs, epics, tasks, and delivery tracking with SuperPM. Use for explicit spec-driven planning, decomposition, or work tracked in .claude/prds and .claude/epics, including optional GitHub/GitLab synchronization. Do not impose this workflow on ordinary coding, debugging, or unrelated pull-request review.
---

# SuperPM

Connect requirements, tasks, implementation, and review through Markdown records. Enter at the requested phase; retain existing project conventions and skip phases outside the task scope.

## Working scope

- Read [conventions.md](references/conventions.md) when creating or updating project records. Resolve reference and script paths from the directory containing this `SKILL.md`.
- Run reports from the target project root, where `.claude/` lives. Keep the installed skill separate from project records.
- Planning, reporting, and code review do not imply permission to post comments, create or close remote issues, push, merge, delete branches, or deploy. Perform those actions only within the user's authorized task.
- Use the available agent and worktree tools. Parallel execution is optional and respects file ownership, dependencies, and the harness's limits.
- Quality gates apply to the selected transition. They do not require every project to use a remote tracker, a new worktree, or every phase.

## Choose the relevant guide

| Phase | Read when | Guide |
|---|---|---|
| Plan | Creating a PRD or translating requirements into a technical epic | [plan.md](references/plan.md) |
| Structure | Decomposing an epic into prioritized tasks with dependencies | [structure.md](references/structure.md) |
| Sync | Remote issue synchronization, comments, closure, or merging is requested | [sync.md](references/sync.md) |
| Execute | Implementing managed tasks or analyzing impact and parallel work streams | [execute.md](references/execute.md) |
| Review | Validating managed work, or creating a PR/MR when requested | [review.md](references/review.md) |
| Track | Reporting status, blockers, priorities, sprints, risk, or time | [track.md](references/track.md) |
| Retro | Reviewing a completed epic or sprint | [retro.md](references/retro.md) |

Load only the relevant guides. [references/templates](references/templates) contains optional API, UI, migration, integration, and refactor starting points.

## Local reports

Prefer the existing helpers for deterministic reports. Bash 4+ is required. Set `SUPERPM_DIR` to this skill's absolute directory; keep the working directory at the project root:

```bash
bash "$SUPERPM_DIR/references/scripts/status.sh"
bash "$SUPERPM_DIR/references/scripts/next.sh"
bash "$SUPERPM_DIR/references/scripts/blocked.sh"
bash "$SUPERPM_DIR/references/scripts/validate.sh"
```

See [track.md](references/track.md) for all commands. Interpret results and disclose unsupported checks rather than treating script output as proof that all gates passed. Initialization is local by default; `init.sh --labels` is a separate remote write.

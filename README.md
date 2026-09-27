# SuperPM

![Skill 工作方式示意](assets/cover.svg)

A file-based project management skill for AI coding agents: turn requirements into epics and tasks, then track delivery with Bash reports.

**PRD → Epic → Tasks → optional issue sync → Execute → Review → Retrospective**

## What it includes

- Seven workflow guides for planning, decomposition, GitHub/GitLab sync, execution, review, tracking, and retrospectives.
- Task priority, dependencies, effort estimates, risk assessment, and review criteria stored in Markdown.
- 20 Bash helpers for project status, next tasks, blockers, sprints, time, risk, and validation.
- Five starting templates: API feature, UI feature, migration, integration, and refactor.

Use the phases needed for your project. Planning and status requests do not create remote issues, publish comments, merge branches, or deploy code.

## Install

Requires Bash 4+ and standard Unix tools. Linux or Git Bash is suitable; on macOS use a current Bash instead of the system Bash 3.2. Remote operations additionally need an authenticated `gh`/`glab` CLI.

```bash
git clone https://github.com/daizhouchen/superpm.git
mkdir -p "$HOME/.claude/skills"
ln -s "$(pwd)/superpm" "$HOME/.claude/skills/superpm"
```

For a project-local installation:

```bash
mkdir -p "your-project/.claude/skills/superpm"
cp -R superpm/. "your-project/.claude/skills/superpm/"
```

Codex users can use `${CODEX_HOME:-$HOME/.codex}/skills` as the installation directory. Check for an existing installation before copying or linking over it. Project records still use `.claude/` regardless of the agent harness.

## Use from your project root

Set `SUPERPM_DIR` to the installed skill directory. Run scripts from the target project:

```bash
SUPERPM_DIR="$HOME/.claude/skills/superpm"
bash "$SUPERPM_DIR/references/scripts/init.sh"
bash "$SUPERPM_DIR/references/scripts/status.sh"
bash "$SUPERPM_DIR/references/scripts/next.sh"
bash "$SUPERPM_DIR/references/scripts/validate.sh"
```

Initialization creates local `.claude/prds`, `epics`, `sprints`, and `templates` directories. Optional `init.sh --labels` creates GitHub labels in the current repository; use it only when that remote change is intended.

Ask your agent to “plan a PRD for authentication,” “break the authentication epic into tasks,” or “show blockers.” [SKILL.md](SKILL.md) routes each phase; [track.md](references/track.md) lists all commands.

## Project records

```text
.claude/
├── prds/<feature>.md
├── epics/<feature>/
│   ├── epic.md
│   ├── <N>.md              # Numbered tasks
│   ├── <N>-analysis.md     # Work-stream analysis
│   ├── <N>-impact.md       # Impact analysis
│   ├── time-log.md
│   ├── retro.md
│   └── updates/<N>/
├── sprints/sprint-<N>.md
└── templates/
```

[Conventions](references/conventions.md) contains frontmatter schemas. Reports read local records; they do not automatically reflect remote issue state. Validation checks structure, fields, missing dependencies, self-dependencies, and impact-analysis presence; it is not a full dependency-cycle or code-quality checker.

## License

[MIT](LICENSE)

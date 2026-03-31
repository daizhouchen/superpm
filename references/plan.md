# Plan — Capture Requirements

This phase turns an idea into a structured PRD with risk assessment, then converts the PRD into a technical epic ready for decomposition.

---

## Writing a PRD

**Trigger**: User wants to plan a new feature, product requirement, or area of work.

### Preflight
- Check if `.claude/prds/<name>.md` already exists — if so, confirm overwrite before proceeding.
- Ensure `.claude/prds/` directory exists; create it if not.
- Feature name must be kebab-case (lowercase, letters/numbers/hyphens, starts with a letter). If not: "❌ Feature name must be kebab-case. Example: user-auth, payment-v2"
- If user mentions a template (e.g., "using the api-feature template"), read `references/templates/<template>.md` first and use it as a starting scaffold.

### Process

**Step 1 — Brainstorming session.** Ask the user these questions (adapt based on context — skip what's already obvious):

**Problem & Users:**
- What problem does this solve?
- Who are the users affected?
- What's the current workaround (if any)?

**Scope & Success:**
- What does success look like? (Must be measurable)
- What's explicitly out of scope?
- What's the MVP vs. full vision?

**Constraints & Risks:**
- What are the constraints (tech, time, resources)?
- What could go wrong? What's the worst-case scenario?
- Are there external dependencies (third-party APIs, other teams)?

**Priority:**
- How urgent is this? (P0–P3)
- Is this blocking anything else?

**Step 2 — Write the PRD.** Create `.claude/prds/<name>.md`:

```markdown
---
name: <feature-name>
description: <one-line summary>
status: backlog
priority: <P0|P1|P2|P3>
risk: <low|medium|high|critical>
created: <run: date -u +"%Y-%m-%dT%H:%M:%SZ">
updated: <same as created>
---

# PRD: <feature-name>

## Executive Summary

## Problem Statement

## User Stories
<!-- Each story must include acceptance criteria -->

## Functional Requirements

## Non-Functional Requirements

## Risk Assessment
### Technical Risks
### Business Risks
### Mitigation Strategies

## Success Criteria
<!-- Must be measurable — numbers, not adjectives -->

## Constraints & Assumptions

## Out of Scope

## Dependencies
### Internal
### External (third-party, other teams)

## MVP Definition
<!-- What's the smallest shippable slice? -->
```

### Quality Gates Before Saving

- [ ] No placeholder text in any section
- [ ] User stories include acceptance criteria
- [ ] Success criteria are measurable (contain numbers or concrete metrics)
- [ ] Out of scope is explicitly listed (not empty)
- [ ] Risk assessment identifies at least one risk with mitigation
- [ ] MVP definition is present and distinct from full scope
- [ ] Priority is set (P0–P3)

**After creation**: Confirm "✅ PRD created: `.claude/prds/<name>.md`" and suggest: "Ready to create technical epic? Say: parse the <name> PRD"

---

## Parsing a PRD into a Technical Epic

**Trigger**: User wants to convert an existing PRD into a technical implementation plan.

### Preflight
- Verify `.claude/prds/<name>.md` exists with valid frontmatter (name, description, status, priority, risk, created).
- Check if `.claude/epics/<name>/epic.md` already exists — confirm overwrite if so.
- **Quality gate check**: Verify the PRD passes all quality gates listed above. If not, list failures and ask user to fix before proceeding (or fix collaboratively).

### Process

Read the PRD fully. Analyze the codebase to understand current architecture. Then produce `.claude/epics/<name>/epic.md`:

```markdown
---
name: <feature-name>
status: backlog
created: <run: date -u +"%Y-%m-%dT%H:%M:%SZ">
updated: <same>
progress: 0%
prd: .claude/prds/<name>.md
github: (will be set on sync)
sprint: (will be set when assigned)
priority: <inherit from PRD>
risk: <inherit from PRD>
estimated_hours: <N>
actual_hours: 0
---

# Epic: <feature-name>

## Overview

## Impact Analysis
### Files/Modules Affected
### Blast Radius Assessment
### Rollback Strategy

## Architecture Decisions
<!-- List each decision with rationale and alternatives considered -->

## Technical Approach
### Frontend Components
### Backend Services
### Infrastructure
### Data Model Changes

## Implementation Strategy
<!-- Order of operations, phasing approach -->

## Task Breakdown Preview
<!-- High-level task list — will be detailed in Structure phase -->

## Dependencies
### Internal (other epics/tasks)
### External (third-party, infra)

## Success Criteria (Technical)

## Estimated Effort
<!-- Break down by area: frontend Xh, backend Xh, infra Xh, tests Xh -->

## Risk Mitigation Plan
<!-- Specific technical mitigations for risks identified in PRD -->
```

**Key constraints:**
- Aim for ≤10 tasks total — prefer simplicity over completeness.
- Look for ways to leverage existing functionality before creating new code.
- Identify parallelization opportunities in the task breakdown preview.
- Impact analysis must cover rollback strategy for high/critical risk epics.

**After creation**: Confirm "✅ Epic created: `.claude/epics/<name>/epic.md`" and suggest: "Ready to decompose into tasks? Say: decompose the <name> epic"

Update PRD status to `active`:
```bash
sed -i.bak "/^status:/c\\status: active" .claude/prds/<name>.md
rm .claude/prds/<name>.md.bak
```

---

## Editing a PRD or Epic

Read the file first, make targeted edits preserving all frontmatter. Update the `updated` frontmatter field with current datetime.

---

## Using Templates

If a template is specified, read `references/templates/<template>.md` and use it as the starting structure. Templates provide:
- Pre-filled section headings relevant to the pattern
- Common risk items for that type of work
- Suggested task breakdown preview
- Typical effort ranges

Templates are guides, not constraints — adapt freely based on the actual requirement.

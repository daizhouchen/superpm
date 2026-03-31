# Review — Validate Quality Before Closing

This phase covers creating pull/merge requests, running automated checks, coordinating code review, and enforcing quality gates before issues can be closed.

---

## When to Enter Review

An issue enters the review phase when:
- All work streams for the issue are completed
- The agent has committed all changes
- Local tests pass (agent should verify before marking stream complete)

---

## Creating a Pull/Merge Request

**Trigger**: Work is complete on an issue and ready for review.

### Preflight
- Verify all streams for the issue are marked `completed` in execution.md.
- Verify no uncommitted changes in the worktree for this issue's files.
- Run a quick test check: detect and run project test suite.

### Process

**Step 1 — Prepare the PR/MR description:**

Read the task file, gather completion notes from stream files, and compile:

```markdown
## Summary
Implements Issue #<N>: <title>
Epic: <epic_name>

## Changes
<bullet list of what changed, grouped by stream>

## Acceptance Criteria
- [x] <criterion 1>
- [x] <criterion 2>

## Testing
- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed

## Impact
- Files changed: <N>
- Risk level: <low|medium|high>

## Time
- Estimated: <N>h
- Actual: <N>h

Closes #<N>
```

**Step 2 — Create the PR/MR:**

```bash
# Detect provider from conventions
if [ "$PROVIDER" = "github" ]; then
  gh pr create \
    --title "Issue #<N>: <task title>" \
    --body-file /tmp/pr-body.md \
    --base main \
    --head epic/<name> \
    --label "epic:<name>"
elif [ "$PROVIDER" = "gitlab" ]; then
  glab mr create \
    --title "Issue #<N>: <task title>" \
    --description "$(cat /tmp/pr-body.md)" \
    --target-branch main \
    --source-branch epic/<name> \
    --label "epic:<name>"
fi
```

Note: If multiple issues share one epic branch, create the PR for the whole epic when all issues are done, or use per-issue branches off the epic branch.

**Step 3 — Update task status:**
```bash
sed -i.bak "/^status:/c\\status: review" <task_file>
rm <task_file>.bak
```

---

## Automated Quality Checks

After creating the PR/MR, verify these checks pass:

### Check List

1. **Tests pass**: Run the project's test suite
   ```bash
   # Auto-detect and run
   [ -f "package.json" ] && npm test
   [ -f "pytest.ini" ] || [ -f "pyproject.toml" ] && pytest
   [ -f "Cargo.toml" ] && cargo test
   [ -f "go.mod" ] && go test ./...
   ```

2. **Lint passes** (if configured):
   ```bash
   [ -f "package.json" ] && npm run lint 2>/dev/null
   [ -f ".eslintrc*" ] && npx eslint . 2>/dev/null
   [ -f "pyproject.toml" ] && ruff check . 2>/dev/null
   ```

3. **Type check passes** (if applicable):
   ```bash
   [ -f "tsconfig.json" ] && npx tsc --noEmit 2>/dev/null
   [ -f "pyproject.toml" ] && mypy . 2>/dev/null
   ```

4. **No secrets committed**: Quick scan for common patterns
   ```bash
   git diff main...HEAD -- '*.ts' '*.js' '*.py' '*.go' | grep -iE '(api_key|secret|password|token)\s*=' && echo "⚠️ Possible secrets in diff"
   ```

5. **CI status** (if configured):
   ```bash
   if [ "$PROVIDER" = "github" ]; then
     gh pr checks <pr_number> --watch
   elif [ "$PROVIDER" = "gitlab" ]; then
     glab ci status
   fi
   ```

### Report Results

```
Review Status for Issue #<N>:
  ✅ Tests: passing (42 tests, 0 failures)
  ✅ Lint: no issues
  ✅ Type check: clean
  ✅ No secrets detected
  ⏳ CI: running...
  
  PR: <url>
  Ready for human review: yes/no
```

---

## Code Review Coordination

### For Solo Developers
When there's no team to review, the LLM performs a quality review:

1. Read the full diff: `git diff main...epic/<name>`
2. Check for:
   - Logic errors or edge cases
   - Missing error handling at system boundaries
   - Performance issues (N+1 queries, unbounded loops)
   - Security concerns (injection, XSS, auth bypass)
   - Consistency with existing code patterns
3. Post findings as a PR comment or present to user directly.

### For Teams
- Assign reviewers if configured
- Post review checklist as PR comment
- Track review status

---

## Quality Gate Enforcement

An issue can only move from `review` to `closed` when:

- [ ] All automated checks pass (tests, lint, type-check)
- [ ] No unresolved review comments
- [ ] All acceptance criteria verified
- [ ] CI pipeline passes (if configured)
- [ ] For high/critical risk: explicit user approval

If any gate fails, report what failed and what needs to be fixed.

---

## Handling Review Feedback

If review finds issues:

1. Create a list of required changes.
2. Launch agent(s) to fix the issues — use the same stream pattern as execute phase.
3. Push fixes, re-run checks.
4. Update PR with "Changes addressed" comment.
5. Re-verify quality gates.

---

## Review for Full Epic

When reviewing an entire epic (all tasks done):

1. Create a single PR for the epic branch → main.
2. Include a comprehensive summary of all issues implemented.
3. Run full test suite.
4. Verify no conflicting changes across issues.
5. Check that epic-level acceptance criteria are met (from the epic.md).

```markdown
## Epic PR: <epic_name>

### Issues Included
- #<N1>: <title> ✅
- #<N2>: <title> ✅
- #<N3>: <title> ✅

### Epic Acceptance Criteria
- [x] <criterion from epic.md>

### Statistics
- Total files changed: <N>
- Total commits: <N>
- Total time: <actual>h (estimated: <estimated>h)

### Test Results
<summary of test run>
```

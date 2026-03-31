# Template: Code Refactoring / Tech Debt

Use this template for refactoring, tech debt cleanup, or architectural improvements.

## PRD Sections to Emphasize
- Current pain points (concrete, not vague)
- Measurable improvement criteria (build time, test time, code duplication %)
- Risk assessment (refactoring can break things)
- Incremental vs big-bang approach

## Suggested Epic Structure

### Architecture Decisions
- Incremental refactor (preferred) vs rewrite
- Strangler fig pattern vs direct replacement
- Feature flag strategy during transition
- Test coverage requirements before refactoring

### Task Breakdown Preview
1. **Baseline metrics** — measure current state (build time, test coverage, complexity) (P0, S, parallel: false)
2. **Test coverage** — add tests for code to be refactored (P0, M, depends_on: [1])
3. **Core refactor** — the main structural change (P0, L, depends_on: [2])
4. **Update consumers** — update code that depends on refactored code (P1, M, depends_on: [3])
5. **Remove old code** — delete deprecated code paths (P2, S, depends_on: [4])
6. **Verify metrics** — compare against baseline (P0, S, depends_on: [3])
7. **Documentation update** — update architecture docs if needed (P3, S, depends_on: [3])

### Common Risks
- Regressions in existing functionality
- Scope creep ("while we're at it...")
- Incomplete migration leaving two patterns
- Breaking changes to internal consumers

### Typical Effort Range
- Focused refactor (1 module): 8-16h
- Cross-cutting refactor: 24-40h
- Major architectural change: 40-100h

### Key Principle
**Test before refactor, not after.** Add tests that validate current behavior, then change the code. If existing tests break, the refactor introduced a regression.

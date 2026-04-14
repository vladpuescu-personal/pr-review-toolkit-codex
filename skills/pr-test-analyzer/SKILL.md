---
name: pr-test-analyzer
description: Review a diff or pull request for test coverage quality and behavioral completeness. Use when functionality changed, tests changed, or a PR needs a focused test-gap review.
---

# PR Test Analyzer

Use this skill to judge whether the tests would catch meaningful regressions.

## Focus

Prioritize:
- critical business logic branches
- negative cases and validation failures
- edge cases and boundary conditions
- async, concurrency, or retry behavior when relevant
- integration points that can fail in production
- brittle tests that overfit to implementation details

## Review approach

1. Understand the behavior introduced or changed by the diff.
2. Map existing or changed tests onto that behavior.
3. Identify the highest-risk gaps first.
4. Prefer behavioral coverage over line-count completeness.
5. Be pragmatic: do not ask for trivial tests that add little bug-catching value.

## Output

Use this structure:

```markdown
## Test Coverage Review

### Critical Gaps
- [file:line] Missing test, rated 8-10/10, and the regression it would catch

### Important Improvements
- [file:line] Missing test, rated 5-7/10, and why it matters

### Test Quality Issues
- [file:line] Existing test is brittle or too coupled to implementation

### Positive Observations
- Coverage that is especially strong
```

Explain what each suggested test should verify and why it matters.

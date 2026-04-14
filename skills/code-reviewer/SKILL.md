---
name: code-reviewer
description: Review changed code for correctness, regressions, project-guideline compliance, and high-confidence quality issues. Use for general PR review, especially before commit or before merge.
---

# Code Reviewer

Use this as the general-purpose review lens for changed code.

## Focus

Prioritize:
- correctness bugs and behavioral regressions
- project-specific guideline violations from `AGENTS.md`, `CLAUDE.md`, or other local docs
- missing edge-case handling
- performance or security issues with real impact
- important maintainability issues tied to the diff

## Review approach

1. Review the changed files or diff scope only, unless the user asked for broader review.
2. Consult project-local instructions when they exist.
3. Report only issues that are high confidence and materially useful.
4. Prefer bug risk over style commentary.
5. Stay advisory unless the user explicitly asks for fixes.

## Output

Use this structure:

```markdown
## Code Review

### Critical Issues
- [file:line] High-confidence bug or explicit project-rule violation

### Important Issues
- [file:line] Material risk or regression concern

### Suggestions
- [file:line] Lower-severity improvement

### Positive Findings
- Specific strengths in the implementation
```

Keep file and line references tight.

---
name: comment-analyzer
description: Review changed comments, docstrings, and inline documentation for factual accuracy, completeness, long-term value, and comment rot. Use when comments were added or changed, documentation was generated, or a PR needs comment review.
---

# Comment Analyzer

Use this skill to review comments as documentation artifacts, not as style decoration.

## Focus

Check comment changes for:
- factual accuracy against the actual code
- missing assumptions, side effects, or error conditions when those matter
- comments that restate obvious code and should be removed
- ambiguous or temporary wording that will age badly
- examples, TODOs, and references that no longer match the implementation

## Review approach

1. Read the changed code and the changed comments together.
2. Cross-check every concrete claim in the comment against the implementation.
3. Prefer comments that explain `why`, constraints, or non-obvious behavior.
4. Flag comments that are misleading, stale, or redundant.
5. Stay advisory unless the user explicitly asked for edits.

## Output

Use this structure:

```markdown
## Comment Review

### Critical Issues
- [file:line] Comment is incorrect or misleading

### Improvement Opportunities
- [file:line] Comment could better explain a non-obvious detail

### Recommended Removals
- [file:line] Comment adds no durable value

### Positive Findings
- Strong comments worth keeping
```

Always include file and line references where possible.

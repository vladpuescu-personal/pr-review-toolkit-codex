---
name: silent-failure-hunter
description: Review error handling, fallback logic, retries, and catch paths for silent failures or confusing recovery behavior. Use when a diff changes error handling, logging, fallbacks, external calls, or user-facing failure states.
---

# Silent Failure Hunter

Use this skill to find places where failures become hard to detect, debug, or understand.

## Focus

Look for:
- swallowed exceptions or empty catch blocks
- broad catches that hide unrelated failures
- returning null, undefined, or defaults on failure without justification
- retries or fallback chains that mask the real issue
- logging without enough context to debug later
- user-visible failures that provide no actionable guidance
- optional chaining or guard logic that silently suppresses required work

## Review approach

1. Enumerate all changed error-handling paths.
2. For each one, ask what failure modes could be hidden.
3. Check whether logging, propagation, and user feedback are proportionate.
4. Treat hidden or unjustified fallback behavior as a serious issue.
5. Stay specific: name the hidden failures and the likely impact.

## Output

Use this structure:

```markdown
## Error Handling Review

### Critical Issues
- Location: [file:line]
- Problem: hidden or swallowed failure
- Hidden Errors: specific failures that could be masked
- User Impact: why users or operators will struggle
- Recommendation: concrete fix

### High-Risk Issues
- Same fields, but lower severity than critical

### Positive Observations
- Error handling that is explicit and well surfaced
```

Prefer concrete failure modes over generic warnings.

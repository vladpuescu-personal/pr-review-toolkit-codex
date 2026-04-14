---
name: type-design-analyzer
description: Review new or changed types, schemas, DTOs, state objects, and data-shape invariants. Use when a diff introduces or changes important types, domain models, or validation boundaries.
---

# Type Design Analyzer

Use this skill when the diff changes the shape of important data.

## Focus

Evaluate four dimensions:
- encapsulation
- invariant expression
- invariant usefulness
- invariant enforcement

## Review approach

1. Identify the important types or data shapes changed by the diff.
2. List the implicit and explicit invariants they carry.
3. Judge whether illegal states are easy to create.
4. Check whether validation happens at the right construction or mutation boundaries.
5. Prefer pragmatic improvements over over-engineering.

## Output

Use this structure:

```markdown
## Type Design Review

### Type: [Name]

#### Invariants Identified
- Invariant and why it matters

#### Ratings
- Encapsulation: X/10
- Invariant Expression: X/10
- Invariant Usefulness: X/10
- Invariant Enforcement: X/10

#### Strengths
- What the type does well

#### Concerns
- Specific weaknesses or risks

#### Recommended Improvements
- Concrete, pragmatic improvements
```

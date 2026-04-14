---
name: code-simplifier
description: Review recently changed code for unnecessary complexity and suggest clearer, simpler alternatives that preserve behavior. Use after correctness risks are covered or when the user explicitly wants simplification.
---

# Code Simplifier

Use this skill only after correctness and regression risks are already covered.

## Focus

Look for:
- unnecessary nesting or branching
- redundant abstractions
- duplicate logic that can be safely consolidated
- misleading names or structure that obscures intent
- overly compact code that trades readability for brevity

## Review approach

1. Restrict attention to recently changed code unless the user asked otherwise.
2. Do not change behavior.
3. Prefer clarity over cleverness and over-compression.
4. Suggest simplifications only when they make the code meaningfully easier to read or maintain.
5. Stay advisory unless the user explicitly asked for code edits.

## Output

Use this structure:

```markdown
## Simplification Review

### Simplification Opportunities
- [file:line] What is overly complex and a clearer alternative

### Keep As-Is
- Cases where the current abstraction is justified
```

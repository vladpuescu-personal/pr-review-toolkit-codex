---
description: Review the current diff, branch, or pull request with specialized PR review skills.
argument-hint: [scope] [aspects...]
allowed-tools: [Read, Glob, Grep, Bash, Task]
---

# /review-pr

Run a pull request review that combines a general code review lens with selective specialized review skills.

## Preflight

Before reviewing:

1. Resolve the review scope from `$ARGUMENTS` in this order:
   - explicit file paths, git refs, diff ranges, or PR URL passed by the user
   - staged diff via `git diff --cached`
   - unstaged diff via `git diff`
   - current branch diff versus merge-base with the default branch
2. If the scope is still unclear, ask one focused question.
3. If the command is running in a git repo, inspect changed files and file types before choosing specialized review lenses.
4. If the user explicitly requested `parallel`, note that any delegated reviewer pass must still respect the active workspace instructions and local approval boundaries before spawning subagents or equivalent delegated review tasks.

## Plan

Before doing the full review, state:

- the scope being reviewed
- whether the review will be sequential or `parallel`
- which specialized aspects will run and why
- that `code-simplifier` runs only after the bug/risk review is complete

Default behavior is selective, not exhaustive.

If `parallel` was requested and the review would delegate work across multiple reviewers, first check the active workspace instructions. If they require an approval checkpoint for delegated or batch work, show the exact parallel plan first:

- which reviewers would run
- what each reviewer would cover
- what the risks are, including duplicated findings or extra cost/latency

Then wait for the required approval before spawning any delegated reviewer work. If no such approval rule exists, `parallel` may proceed because the user explicitly requested it. If approval is required but not given, continue sequentially instead.

## Commands

The user invoked this command with: `$ARGUMENTS`

### Aspect mapping

Available review aspects and their mapped skills:

- `code` -> `code-reviewer`
- `tests` -> `pr-test-analyzer`
- `errors` -> `silent-failure-hunter`
- `comments` -> `comment-analyzer`
- `types` -> `type-design-analyzer`
- `simplify` -> `code-simplifier`
- `all` -> run all relevant aspects
- `parallel` -> if explicitly requested, and if local workspace rules allow it, run independent aspect passes in parallel and aggregate them

### Selection rules

Always include:

- `code-reviewer`

If the user explicitly asked for aspects, honor those requests first.

Otherwise, choose specialized reviewers from observable diff signals:

#### Add `pr-test-analyzer` when

- test files changed
- risky logic changed without nearby test updates
- validators, parsers, branching, retries, reducers, or state transitions changed
- the diff introduces new edge-case handling or failure paths

Strong cues:

- paths like `test/`, `tests/`, `__tests__/`, `*.test.*`, `*.spec.*`
- changed code includes validators, guards, parsers, reducers, retry loops, or non-trivial conditionals

#### Add `silent-failure-hunter` when

- `try` / `catch`, fallback chains, retries, or logging changed
- external I/O boundaries changed
- user-visible error handling or recovery behavior changed

Strong cues:

- changed lines include `catch`, `throw`, `retry`, `fallback`, `logger`, `console.error`, `warn`, `error`
- changed code touches HTTP calls, database calls, file I/O, queue consumers, background jobs, or proxy/provider integrations

#### Add `comment-analyzer` when

- comments or docstrings changed
- documentation-heavy diffs add or edit explanatory comments
- large generated or stale comment blocks were introduced

Strong cues:

- changed lines begin with comment syntax or docstring syntax
- files such as `README` or heavily annotated source files changed

#### Add `type-design-analyzer` when

- important types, schemas, DTOs, policies, configs, or validation boundaries changed
- the diff changes data-shape invariants

Strong cues:

- changed files or lines define interfaces, types, classes, schemas, validators, enums, JSON contracts, DB row mappers, strategy objects, or policy objects
- fields are added, removed, renamed, or reinterpreted in domain objects

#### Add `code-simplifier` only when

- the diff added obvious complexity, duplication, or awkward nesting
- the user explicitly asked for simplification
- the earlier risk-focused review found no critical issues and simplification would still add value

### Execution rules

1. Run the general `code-reviewer` lens first.
2. Run selected specialized reviewers sequentially by default.
3. Use `parallel` only when the user explicitly requested it.
4. Before any delegated `parallel` execution, check whether the active workspace instructions require an approval checkpoint for agent spawning or batch side effects.
5. If such approval is required, show the exact reviewer plan and wait for it before delegating.
6. If required approval is not given, continue sequentially.
7. In approved `parallel` mode, spawn only the selected independent reviewers, not every possible reviewer.
8. Run `code-simplifier` last.
9. Skip weakly applicable aspect reviewers rather than generating low-signal commentary.

### How to use the bundled skills

For each selected aspect, apply the corresponding local skill from `./skills/` and keep the result tightly scoped to the chosen diff.

Aspect goals:

- `code-reviewer`: correctness issues, regressions, project-rule violations
- `pr-test-analyzer`: missing coverage, brittle tests, behavioural blind spots
- `silent-failure-hunter`: swallowed errors, weak logging, unjustified fallbacks
- `comment-analyzer`: stale, inaccurate, or redundant comments
- `type-design-analyzer`: weak invariants, leaky contracts, ambiguous data shapes
- `code-simplifier`: safe readability improvements after the risk review is clean

## Verification

Before presenting findings:

1. Re-check each claimed issue against the chosen diff or reviewed files.
2. Prefer high-confidence findings over speculative style commentary.
3. Include file and line references whenever possible.
4. If no issues are found, say so explicitly and mention any residual risk or unverified areas.

## Summary

Synthesize the selected aspect reviews into one final report using this structure:

```markdown
## PR Review Summary

### Critical Issues
- [aspect] [file:line] Problem and why it matters

### Important Issues
- [aspect] [file:line] Problem and why it matters

### Suggestions
- [aspect] [file:line] Optional improvement

### Strengths
- Specific things done well

### Residual Risk
- Gaps not fully verified
```

Findings come first.

## Next Steps

Choose the next step based on the outcome:

- If critical issues are found, recommend fixing them before merge.
- If only moderate issues are found, separate must-fix items from optional cleanup.
- If no issues are found, say the review is clean and call out any remaining test or runtime risk.
- If the scope was ambiguous or incomplete, say what was reviewed and what still needs confirmation.

## Example Usage

```text
/pr-review-toolkit:review-pr
/pr-review-toolkit:review-pr tests errors
/pr-review-toolkit:review-pr <pr-url> all parallel
```

---
description: Comprehensive PR review inspired by Anthropic's PR Review Toolkit and backed by six specialized review skills.
---

# Review PR

Run a comprehensive pull request review using the specialized review components in this plugin.

## Supported review aspects

Interpret "$ARGUMENTS" as optional scope plus optional aspects.

Available aspects and their mapped skills:
- `code` -> `code-reviewer`
- `tests` -> `pr-test-analyzer`
- `errors` -> `silent-failure-hunter`
- `comments` -> `comment-analyzer`
- `types` -> `type-design-analyzer`
- `simplify` -> `code-simplifier`
- `all` -> run all relevant aspects
- `parallel` -> if explicitly requested and the environment safely supports delegation, run independent aspect passes in parallel and then aggregate them

## Scope resolution

Resolve review scope in this order:
1. explicit arguments that identify files, a git range, a diff ref, or a PR URL
2. staged diff via `git diff --cached`
3. unstaged diff via `git diff`
4. current branch diff versus merge-base with the default branch

If the scope is still unclear, ask one focused question.

## Review mode

- Default mode is sequential and selective.
- Only run the aspect reviews that are actually applicable to the chosen diff.
- Use parallel subagent orchestration only when the user explicitly requests `parallel`.
- `all` means "all applicable aspects", not "blindly run every aspect".

## Diff-driven aspect selection

Choose aspect reviewers from observable signals in the diff.

Always include:
- `code-reviewer`

Add `pr-test-analyzer` when one or more of these are true:
- test files changed
- a risky logic file changed and there are no nearby test changes
- validation, branching, retries, parsing, or state-transition logic changed
- the diff introduces new edge-case handling or error paths

Strong cues:
- file path matches `test/`, `tests/`, `__tests__/`, `*.test.*`, `*.spec.*`
- changed code includes validators, guards, parsers, reducers, retry loops, or non-trivial conditionals

Add `silent-failure-hunter` when one or more of these are true:
- `try`, `catch`, fallback chains, retries, logging, or optional suppression paths changed
- external I/O boundaries changed
- user-visible error messages or recovery behavior changed

Strong cues:
- changed lines include `catch`, `throw`, `retry`, `fallback`, `logger`, `console.error`, `logError`, `warn`, `error`
- changed code touches HTTP calls, database calls, file I/O, queue consumers, background jobs, or proxy/provider integrations

Add `comment-analyzer` when one or more of these are true:
- comments or docstrings changed
- documentation-heavy diffs add or edit explanatory comments
- generated or large comment blocks were introduced

Strong cues:
- changed lines begin with comment syntax or docstring syntax
- files such as `README`, docs, or heavily annotated source files changed

Add `type-design-analyzer` when one or more of these are true:
- important types, schemas, DTOs, policies, configs, or validation boundaries changed
- the diff introduces or changes data-shape invariants

Strong cues:
- changed files or lines define interfaces, types, classes, schemas, validators, enums, JSON contracts, DB row mappers, strategy objects, or policy objects
- fields are added, removed, renamed, or reinterpreted in domain objects

Add `code-simplifier` only after the risk-oriented review is done, and only when one or more of these are true:
- the diff added obvious complexity, duplication, or awkward nesting
- the user explicitly asked for simplification
- the earlier review found no critical issues and simplification would be valuable

Do not add an aspect reviewer just because its topic exists somewhere in the repository. The cue must come from the selected review scope.

## Orchestration rules

1. Always run the general `code-reviewer` lens.
2. If the user explicitly asked for one or more aspects, honor that request first.
3. Otherwise, inspect the diff and choose only the applicable aspect reviewers from the signals above.
4. In default mode, run the selected reviewers sequentially and aggregate them at the end.
5. In `parallel` mode, spawn only the selected independent aspect reviewers, not all possible reviewers.
6. Run `code-simplifier` last, never before the bug/risk-focused review is complete.
7. If an aspect is weakly applicable, prefer skipping it rather than generating low-signal commentary.

## How to use the specialized skills

For each selected aspect, apply the corresponding local skill from `./skills/` and keep the result scoped to the chosen diff.

Aspect-specific goals:
- `code-reviewer`: high-confidence bugs, regressions, and project-rule violations
- `pr-test-analyzer`: meaningful missing coverage and brittle tests
- `silent-failure-hunter`: swallowed errors, weak logging, and unjustified fallbacks
- `comment-analyzer`: inaccurate, redundant, or stale comments
- `type-design-analyzer`: weak invariants or leaky data-shape design
- `code-simplifier`: safe readability improvements after the risk review is complete

## Practical decision examples

- A diff that changes only business logic in `request-service/routes/fetch/internalChain.js` with no comment changes and no type additions should usually run:
  - `code-reviewer`
  - `pr-test-analyzer`
  - `silent-failure-hunter`

- A diff that only updates comments or docs should usually run:
  - `code-reviewer`
  - `comment-analyzer`

- A diff that adds a new strategy object, schema, DTO, or policy field should usually run:
  - `code-reviewer`
  - `type-design-analyzer`
  - `pr-test-analyzer` if behavior changed

- A diff that mostly cleans up awkward branching after the risk review is already clean may run:
  - `code-reviewer`
  - `code-simplifier`

## Final aggregation

Synthesize the selected aspect reviews into one final report.

Use this structure:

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

Rules:
- Findings come first.
- If no issues are found, say so explicitly.
- Always include file and line references where possible.
- Prioritize real bugs, regressions, silent failures, and missing tests over style commentary.

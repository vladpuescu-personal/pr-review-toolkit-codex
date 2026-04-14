# PR Review Toolkit Codex

A Codex-native port of Anthropic's Claude Code `pr-review-toolkit`.

GitHub repo: https://github.com/vladpuescu-personal/pr-review-toolkit-codex

This plugin adds:
- a plugin mention entry point via `@PR Review Toolkit`
- six specialized review skills:
  - `code-reviewer`
  - `pr-test-analyzer`
  - `silent-failure-hunter`
  - `comment-analyzer`
  - `type-design-analyzer`
  - `code-simplifier`

## What it does

`@PR Review Toolkit` routes the request through the most relevant specialized lenses for the current diff, branch, or explicit scope.

Default behavior is selective:
- always include the general code review lens
- add test review when the diff suggests test risk
- add error-handling review when the diff touches failure paths
- add comment review when comments changed
- add type-design review when schemas or invariants changed
- run simplification last, only when appropriate

`parallel` is explicit opt-in.

## Installation

At the moment this is intended for local Codex plugin installation, not an official public Codex marketplace flow.

### Option 1: Manual install

1. Clone this repo somewhere on your machine.
2. Make sure the plugin ends up at:

```text
~/plugins/pr-review-toolkit
```

3. Add this entry to:

```text
~/.agents/plugins/marketplace.json
```

Example marketplace file:

```json
{
  "name": "my-local-plugins",
  "interface": {
    "displayName": "My Local Plugins"
  },
  "plugins": [
    {
      "name": "pr-review-toolkit",
      "source": {
        "source": "local",
        "path": "./plugins/pr-review-toolkit"
      },
      "policy": {
        "installation": "AVAILABLE",
        "authentication": "ON_INSTALL"
      },
      "category": "Productivity"
    }
  ]
}
```

4. Restart the Codex desktop app.
5. Open the Plugins screen in Codex.
6. Switch the marketplace picker to your local marketplace (for example `My Local Plugins` or `Username Local Plugins`).
7. Find `PR Review Toolkit` and click `Install`.
8. Start a new thread after install. In the current Codex build, the reliable entry point is `@PR Review Toolkit`, not the slash command list.

### What this looks like

Find the plugin in your local marketplace, then open its install sheet and confirm the install.

![Find PR Review Toolkit in your local marketplace](find-in-local-plugins.png)

![Install PR Review Toolkit from the Plugins screen](install-plugin.png)

### Option 2: Install helper

From the plugin repo root, run:

```bash
bash scripts/install-local.sh
```

This will:
- symlink the current repo into `~/plugins/pr-review-toolkit`
- create or update `~/.agents/plugins/marketplace.json`
- preserve any existing plugin entries

Then:
- restart Codex
- open the Plugins screen
- select your local marketplace
- click `Install` on `PR Review Toolkit`

If the plugin is visible in the marketplace but the slash command is still missing, that usually means one of two things: the plugin is not installed yet, or this Codex build is exposing the plugin through `@` mentions and skills instead of slash commands.

## Usage

Note: seeing the plugin in the marketplace is not enough by itself. After installation, the reliable entry point in the current Codex build is an `@PR Review Toolkit` plugin mention.

Primary usage:

```text
@PR Review Toolkit review this before I merge
@PR Review Toolkit review the current diff
@PR Review Toolkit check for test gaps in these changes
```

If you want to be explicit with the plugin mention object, Codex may render it like this:

```text
[@PR Review Toolkit](plugin://pr-review-toolkit@vlad-local) review this before I merge
```

Targeted review prompts:

```text
@PR Review Toolkit focus on error handling and fallbacks in the current diff
@PR Review Toolkit check comments and type design in these changes
@PR Review Toolkit simplify the recent refactor if the correctness review is clean
```

Slash-command support for local plugins appears to be inconsistent in the current Codex build. The `commands/review-pr.md` file is still included, but the supported path today is plugin mention + skill routing.

## Repo layout

```text
pr-review-toolkit/
  .codex-plugin/plugin.json
  commands/review-pr.md
  skills/
    code-reviewer/
    pr-test-analyzer/
    silent-failure-hunter/
    comment-analyzer/
    type-design-analyzer/
    code-simplifier/
  scripts/install-local.sh
```

## Notes

- This is a Codex-native adaptation, not a byte-for-byte clone of the Claude plugin runtime.
- The structure is intentionally close to the Claude version: one orchestrator command plus specialized review components.
- The plugin is designed to be conservative by default and only expand into more review lenses when the diff warrants it.

## License

MIT

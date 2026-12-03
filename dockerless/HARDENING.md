<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint--dockerless/v1.85.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint--dockerless/v1.85.0** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the 'Run' step expands an env var without quotes. ACTION_PATH is set from ${{ github.action_path }}, and the line is `run: $ACTION_PATH/../entrypoint.sh`. Without quotes, the shell splits the value on whitespace and expands globs. Quote it: `run: "$ACTION_PATH/../entrypoint.sh"`.

Locations:

- `action.yml:86`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted $ACTION_PATH in the Run step of action.yml. The line is now run: '"$ACTION_PATH/../entrypoint.sh"'. The outer single quotes are YAML quoting, so the shell gets a double-quoted path. A path with spaces or glob characters now stays one word. The step runs under bash, and nothing else in the file changed. I didn't run the action after the edit.


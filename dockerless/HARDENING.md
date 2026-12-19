<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint--dockerless/v1.85.3

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint--dockerless/v1.85.3** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: an unquoted shell variable holds workflow-controlled data. In the 'Run' step, ACTION_PATH is set from ${{ github.action_path }} and then expanded without quotes: `run: $ACTION_PATH/../entrypoint.sh`. Because the expansion is unquoted, the shell splits the value on whitespace and expands glob characters. Quote it: `run: "$ACTION_PATH/../entrypoint.sh"`.

Locations:

- `action.yml:85`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Put double quotes around $ACTION_PATH in the bash 'Run' step of action.yml, giving run: '"$ACTION_PATH/../entrypoint.sh"'. Paths with spaces or glob characters no longer get split or expanded.


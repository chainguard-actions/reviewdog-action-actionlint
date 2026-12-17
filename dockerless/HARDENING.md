<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint--dockerless/v1.85.2

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint--dockerless/v1.85.2** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the 'Run' step expands ACTION_PATH without quotes. ACTION_PATH comes from ${{ github.action_path }}, which is workflow-controlled data. Offending line: `run: $ACTION_PATH/../entrypoint.sh`. Fix: `run: "$ACTION_PATH/../entrypoint.sh"`.

Locations:

- `action.yml:85`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the 'Run' step now quotes the path it runs: "$ACTION_PATH/../entrypoint.sh". The step uses bash, so this quoted form is correct. Nothing else changed, and I didn't run the action to test it.


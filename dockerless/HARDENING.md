<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint--dockerless/v1.85.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint--dockerless/v1.85.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: an unquoted shell variable expansion of workflow-controlled data. In the 'Run' step, ACTION_PATH is set from ${{ github.action_path }} and then used unquoted: `run: $ACTION_PATH/../entrypoint.sh`. If the path contains spaces it gets split into several words, and if it contains glob characters the shell expands them. Fix: quote it, e.g. `run: "$ACTION_PATH/../entrypoint.sh"`.

Locations:

- `action.yml:86`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I quoted the ACTION_PATH expansion in the 'Run' step of action.yml. The line now reads `run: '"$ACTION_PATH/../entrypoint.sh"'`: the outer single quotes are YAML quoting, so bash receives "$ACTION_PATH/../entrypoint.sh". A path with spaces or glob characters now stays one word instead of being split or expanded. I didn't change anything else, and I didn't run the action to test it. A search found no ${{ }} expressions in the .sh scripts.


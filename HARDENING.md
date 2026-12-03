<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint/v1.85.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint/v1.85.0** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in dockerless/action.yml, the 'Run' step runs `run: $ACTION_PATH/../entrypoint.sh`. ACTION_PATH comes from ${{ github.action_path }} and is expanded without quotes. It should be quoted: "$ACTION_PATH/../entrypoint.sh".

Locations:

- `dockerless/action.yml:88`

### script-injection (severity: high)

The entrypoint script passes workflow-controlled inputs to eval: `eval "set -- ${INPUT_ACTIONLINT_FLAGS}"` (line 39) and `eval "set -- ${INPUT_REVIEWDOG_FLAGS}"` (line 54). These values come from inputs.actionlint_flags and inputs.reviewdog_flags. eval runs any $(...), backticks, ';' or '|' in them, so they are executed as shell code.

Locations:

- `entrypoint.sh:39`
- `entrypoint.sh:54`

### unsafe-shell (severity: high)

Remote script piped straight into bash: `curl -sSL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4.../scripts/download-actionlint.bash | bash -s -- "$ACTIONLINT_VERSION"`. The URL is pinned to a commit, but it should be downloaded to a file (ideally checksum-verified) and then run as a separate step.

Locations:

- `scripts/install-actionlint.sh:18`

### unsafe-shell (severity: high)

Remote script piped straight into sh: `curl -sSL https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed7.../install.sh | sh -s -- -b "$INSTALL_DIR" ...`. It should be downloaded to a file first and then run as a separate step.

Locations:

- `scripts/install-reviewdog.sh:17`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, unsafe-shell

**Notes:**

dockerless/action.yml: the Run step now quotes the entrypoint path ("$ACTION_PATH/../entrypoint.sh"). entrypoint.sh: removed both `eval "set -- ..."` lines. The actionlint and reviewdog flags are now split with xargs, which respects quotes the way the eval did but runs nothing in them. Each split is wrapped in an empty-input check, uses `xargs -r`, and stops the script if a quote is left unclosed. The resulting lists are passed to the two commands as bash arrays, written so an empty list doesn't trip `set -u` on bash 3.2. The arrays need bash, so I changed the shebang to #!/bin/bash. bash is there in every place the script runs: the Dockerfile installs it with apk, the dockerless variant runs on the runner, and the docker action.yml uses the upstream prebuilt image, which has its own entrypoint. reviewdog still reads its input from the pipe, as before. install-actionlint.sh and install-reviewdog.sh: each installer is now downloaded to a temp file with `curl -sSfL -o`, run with the same arguments minus the `-s --` from the pipe form, and deleted on exit. Neither installer is checked against a checksum; both URLs are still pinned to a commit. Nothing was run or tested.


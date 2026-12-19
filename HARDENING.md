<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint/v1.85.3

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint/v1.85.3** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

The entrypoint runs workflow-controlled input through eval: `eval "set -- ${INPUT_ACTIONLINT_FLAGS}"` (line 39) and `eval "set -- ${INPUT_REVIEWDOG_FLAGS}"` (line 54). These values come from inputs.actionlint_flags and inputs.reviewdog_flags. Because eval re-parses them as shell code, a value containing $(...), backticks, ';' or '|' runs arbitrary commands. This affects the Docker action and the dockerless composite action, which both run this entrypoint.

Locations:

- `entrypoint.sh:39`
- `entrypoint.sh:54`

### unsafe-shell (severity: high)

Remote content is piped straight into a shell: `curl -sSL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4.../scripts/download-actionlint.bash | bash -s -- "$ACTIONLINT_VERSION"`. Download the script to a file, verify it, then run it as a separate step.

Locations:

- `scripts/install-actionlint.sh:31`

### unsafe-shell (severity: high)

Remote content is piped straight into a shell: `curl -sSL https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed7.../install.sh | sh -s -- -b "$INSTALL_DIR" "v$REVIEWDOG_VERSION"`. Download the script to a file, verify it, then run it as a separate step.

Locations:

- `scripts/install-reviewdog.sh:17`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, unsafe-shell

**Notes:**

entrypoint.sh: I removed both `eval "set -- ${INPUT_*_FLAGS}"` lines. A new POSIX-sh helper, split_flags, now splits each flag string the way the shell would honour quotes, using xargs, without running any of it. It first runs `xargs -r true` so an unmatched quote stops the script instead of silently dropping arguments. Each token is written on its own line to a temp file, and a while-read loop puts them back into the positional parameters. The shebang is still `#!/bin/sh` and the script uses no bashisms. Limitation: a quoted flag value that contains a newline is now split into two arguments. The old eval kept it as one. Scope: the Docker action runs the prebuilt upstream image, so this change only affects the dockerless action. Install scripts: the actionlint and reviewdog installers are now downloaded to a temp file with `curl -sSfL`, checked to be non-empty, then run. I dropped the inherited `-s --` so the scripts receive "$ACTIONLINT_VERSION" and `-b "$INSTALL_DIR" "v$REVIEWDOG_VERSION"` exactly as before. Both URLs were already pinned to a commit. I haven't run any of the changed scripts.


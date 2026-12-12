<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint/v1.85.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint/v1.85.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

entrypoint.sh runs workflow-controlled inputs through eval: `eval "set -- ${INPUT_ACTIONLINT_FLAGS}"` (line 39) and `eval "set -- ${INPUT_REVIEWDOG_FLAGS}"` (line 54). These come from inputs.actionlint_flags and inputs.reviewdog_flags, so eval runs any shell metacharacters in them, such as ';', '$(...)' or backticks. Upstream did not use eval here (it expanded the vars unquoted). Use word splitting with no eval instead, e.g. `# shellcheck disable=SC2086` with set -- ${INPUT_...}.

Locations:

- `entrypoint.sh:39`
- `entrypoint.sh:54`

### unsafe-shell (severity: high)

scripts/install-actionlint.sh pipes remote content straight into a shell: `curl -sSL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4.../scripts/download-actionlint.bash | bash -s -- "$ACTIONLINT_VERSION"`. Download the script to a file first, check it, then run it.

Locations:

- `scripts/install-actionlint.sh:31`

### unsafe-shell (severity: high)

scripts/install-reviewdog.sh pipes remote content straight into a shell: `curl -sSL https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed7.../install.sh | sh -s -- -b "$INSTALL_DIR" ...`. Download the script to a file first, check it, then run it.

Locations:

- `scripts/install-reviewdog.sh:17`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, unsafe-shell

**Notes:**

entrypoint.sh: I replaced both `eval "set -- ${INPUT_*_FLAGS}"` lines with a quote-aware split. It checks the quoting with `xargs -r true`, then reads the tokens into arrays through `xargs -r sh -c 'printf "%s\0" "$@"' sh`, guarded by `[ -n ]`. Quoted flag values such as -ignore="foo bar" still come through as one argument, the way they did with eval, but nothing in them is run. I did not use the unquoted `set -- ${VAR}` the finding suggested, because that would drop the quoting upstream supports. The arrays are expanded with `${arr[@]+...}` so `set -u` doesn't fail when they're empty. I changed the shebang to bash: the Dockerfile already installs bash (apk add bash), and the dockerless action runs the script with bash on the runner. install-actionlint.sh and install-reviewdog.sh now download the installer to a mktemp file with `curl -f`, check the file isn't empty, run it with no '-s'/'--' (arguments otherwise unchanged), then delete it.


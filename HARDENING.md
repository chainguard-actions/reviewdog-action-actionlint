<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint/v1.85.2

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint/v1.85.2** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

The entrypoint script passes inputs to eval. Line 39 runs `eval "set -- ${INPUT_ACTIONLINT_FLAGS}"` and line 54 runs `eval "set -- ${INPUT_REVIEWDOG_FLAGS}"`. These values come from the actionlint_flags and reviewdog_flags inputs, and eval runs any $(...), backticks, ';' or '|' they contain as shell code. The upstream unquoted word-splitting did not execute anything, so this is a new command-injection path. Remove the eval and split the flags without evaluating them.

Locations:

- `entrypoint.sh:39`
- `entrypoint.sh:54`

### unsafe-shell (severity: high)

scripts/install-actionlint.sh pipes a remote script straight into bash: `curl -sSL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4f.../scripts/download-actionlint.bash | bash -s -- "$ACTIONLINT_VERSION"`. It also downloads from a third-party fork (kjanat/actionlint) instead of upstream rhysd/actionlint. The dockerless composite action and the Docker build both run this script. Download the script to a file, verify it, then run it.

Locations:

- `scripts/install-actionlint.sh:31`

### unsafe-shell (severity: high)

scripts/install-reviewdog.sh pipes a remote script straight into sh: `curl -sSL https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed74.../install.sh | sh -s -- -b "$INSTALL_DIR" ...`. The dockerless composite action runs this script. Download the script to a file first, then run it.

Locations:

- `scripts/install-reviewdog.sh:17`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, unsafe-shell

**Notes:**

entrypoint.sh: I took out both `eval "set -- ${INPUT_*_FLAGS}"` lines. The flags are now split with the quote-aware xargs method into bash arrays (actionlint_args, reviewdog_args), with an empty-value guard, a `xargs -r true` check that fails on an unmatched quote, and a NUL-delimited read loop. This keeps upstream's quote handling (for example -ignore="foo bar") but nothing in the value gets run. The arrays are expanded in a way that also works with set -u on bash 3.2. I changed the shebang to #!/bin/bash: the Dockerfile already installs bash (`apk add ... bash`), and the dockerless composite action runs on runners that have bash. install-actionlint.sh and install-reviewdog.sh now download the installer to a temp file with curl -f, check that the file is not empty and starts with a shebang, and then run it as `bash "$f" VERSION` / `sh "$f" -b DIR vVERSION`. I dropped `-s --` and kept the arguments as upstream had them. The script URLs are still pinned to the same commits. I did not move actionlint to rhysd/actionlint. The pinned version 1.17.1 is published by kjanat/actionlint (the Windows branch downloads its release zip from there too). rhysd only has 1.7.x, so the rhysd URL would most likely fail. One more caveat: the downloaded installers are only sanity-checked, not checked against a SHA-256, because I had no known hash for them.


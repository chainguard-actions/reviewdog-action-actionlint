<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint/v1.85.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint/v1.85.0** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

The Docker action entrypoint runs workflow-controlled inputs through eval. `eval "set -- ${INPUT_ACTIONLINT_FLAGS}"` (line 39) and `eval "set -- ${INPUT_REVIEWDOG_FLAGS}"` (line 54) evaluate the contents of inputs.actionlint_flags and inputs.reviewdog_flags as shell code. A value containing $(...), backticks, ';' or similar runs arbitrary commands. Both action.yml (Docker, entrypoint /entrypoint.sh) and dockerless/action.yml call this script.

Locations:

- `entrypoint.sh:39`
- `entrypoint.sh:54`

### unsafe-shell (severity: high)

A supporting script pipes remote content straight into a shell: `curl -sSL https://raw.githubusercontent.com/kjanat/actionlint/<sha>/scripts/download-actionlint.bash | bash -s -- ...`. The dockerless composite action runs this script. The download should be saved to a file, verified, and then run.

Locations:

- `scripts/install-actionlint.sh:18`

### unsafe-shell (severity: high)

A supporting script pipes remote content straight into a shell: `curl -sSL https://raw.githubusercontent.com/reviewdog/reviewdog/<sha>/install.sh | sh -s -- -b "$INSTALL_DIR" ...`. The dockerless composite action runs this script. The download should be saved to a file, verified, and then run.

Locations:

- `scripts/install-reviewdog.sh:17`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed entrypoint.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/entrypoint.sh b/entrypoint.sh
index c3455fd..8265a7b 100755
--- a/entrypoint.sh
+++ b/entrypoint.sh
@@ -1,4 +1,4 @@
-#!/bin/sh
+#!/bin/bash
 
 set -eu
 
@@ -33,11 +33,18 @@ export REVIEWDOG_GITHUB_API_TOKEN="${INPUT_GITHUB_TOKEN}"
 actionlint_out="$(mktemp)"
 trap 'rm -f "${actionlint_out}"' EXIT
 
-set +e
 # Re-split INPUT_ACTIONLINT_FLAGS following shell quoting rules so that
 # flag values containing spaces (e.g. -ignore="foo bar") survive intact.
-eval "set -- ${INPUT_ACTIONLINT_FLAGS}"
-actionlint -oneline "$@" > "${actionlint_out}"
+# Uses a quote-aware xargs split instead of eval so nothing is executed.
+actionlint_args=()
+if [ -n "${INPUT_ACTIONLINT_FLAGS:-}" ]; then
+  printf '%s' "${INPUT_ACTIONLINT_FLAGS}" | xargs -r true >/dev/null   # fails on an unmatched quote
+  while IFS= read -r -d '' t; do actionlint_args+=("$t"); done \
+    < <(printf '%s' "${INPUT_ACTIONLINT_FLAGS}" | xargs -r sh -c 'printf "%s\0" "$@"' sh)
+fi
+
+set +e
+actionlint -oneline ${actionlint_args[@]+"${actionlint_args[@]}"} > "${actionlint_out}"
 actionlint_exit=$?
 set -e
 
@@ -51,7 +58,13 @@ fi
 
 # Re-split INPUT_REVIEWDOG_FLAGS following shell quoting rules so that flag
 # values containing spaces (e.g. -diff="git diff main") survive intact.
-eval "set -- ${INPUT_REVIEWDOG_FLAGS}"
+# Uses a quote-aware xargs split instead of eval so nothing is executed.
+reviewdog_args=()
+if [ -n "${INPUT_REVIEWDOG_FLAGS:-}" ]; then
+  printf '%s' "${INPUT_REVIEWDOG_FLAGS}" | xargs -r true >/dev/null   # fails on an unmatched quote
+  while IFS= read -r -d '' t; do reviewdog_args+=("$t"); done \
+    < <(printf '%s' "${INPUT_REVIEWDOG_FLAGS}" | xargs -r sh -c 'printf "%s\0" "$@"' sh)
+fi
 
 while read -r r; do
   shellcheck_output=" shellcheck reported issue in this script: "
@@ -75,7 +88,7 @@ done < "${actionlint_out}" \
         -fail-level="${INPUT_FAIL_LEVEL}" \
         -fail-on-error="${INPUT_FAIL_ON_ERROR}" \
         -level="${INPUT_LEVEL}" \
-        "$@"
+        ${reviewdog_args[@]+"${reviewdog_args[@]}"}
 exit_code=$?
 
 exit "${exit_code}"

```

Locations:

- `entrypoint.sh`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed scripts/install-actionlint.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/scripts/install-actionlint.sh b/scripts/install-actionlint.sh
index 08dff34..71e51b4 100755
--- a/scripts/install-actionlint.sh
+++ b/scripts/install-actionlint.sh
@@ -15,4 +15,7 @@ else
 fi
 
 cd "$INSTALL_DIR"
-curl -sSL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4f0d039744455b87aef1c647fb8b66d37b/scripts/download-actionlint.bash | bash -s -- "$ACTIONLINT_VERSION"
+INSTALL_SCRIPT="$(mktemp)"
+trap 'rm -f "$INSTALL_SCRIPT"' EXIT
+curl -sSfL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4f0d039744455b87aef1c647fb8b66d37b/scripts/download-actionlint.bash -o "$INSTALL_SCRIPT"
+bash "$INSTALL_SCRIPT" "$ACTIONLINT_VERSION"

```

Locations:

- `scripts/install-actionlint.sh`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed scripts/install-reviewdog.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/scripts/install-reviewdog.sh b/scripts/install-reviewdog.sh
index bdb857a..a87589c 100755
--- a/scripts/install-reviewdog.sh
+++ b/scripts/install-reviewdog.sh
@@ -14,4 +14,7 @@ else
   INSTALL_DIR=/usr/local/bin/
 fi
 
-curl -sSL https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed74df59de7ebfd9276afabd62ea2de4d7dd/install.sh | sh -s -- -b "$INSTALL_DIR" "v$REVIEWDOG_VERSION"
+INSTALL_SCRIPT="$(mktemp)"
+trap 'rm -f "$INSTALL_SCRIPT"' EXIT
+curl -sSfL https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed74df59de7ebfd9276afabd62ea2de4d7dd/install.sh -o "$INSTALL_SCRIPT"
+sh "$INSTALL_SCRIPT" -b "$INSTALL_DIR" "v$REVIEWDOG_VERSION"

```

Locations:

- `scripts/install-reviewdog.sh`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, unsafe-shell, prior-fix

**Notes:**

I fixed all six findings (one script-injection, two unsafe-shell, three prior-fix). This applies the same changes the previous harden made. Nothing has been run or tested yet.

**script-injection (`entrypoint.sh`):** the script no longer passes `actionlint_flags` and `reviewdog_flags` to `eval`. It now splits each value into a bash array with a quote-aware `xargs` split:
- A guard skips the split when the value is empty.
- A check fails the step if the value has an unmatched quote.
- The arrays are expanded with `${arr[@]+...}`, so `set -u` does not fail when they are empty.
- Quoted values with spaces (like `-ignore="foo bar"`) still arrive as one argument, as they did with `eval`. Text such as `$(...)`, backticks or `;` is now passed as plain text instead of being run.

The arrays need bash, so I changed the shebang from `#!/bin/sh` to `#!/bin/bash`. That is safe in both places the script runs: the Dockerfile installs bash (`apk add ... bash`), and the dockerless action runs on GitHub's runners, which have bash.

**unsafe-shell (both install scripts):** each script now downloads the installer to a temp file with `curl -f` and then runs it, instead of piping it into a shell. The temp file is deleted on exit. I dropped the `-s --` from the pipe form, so the arguments reach the installer exactly as before: `bash "$INSTALL_SCRIPT" "$ACTIONLINT_VERSION"` and `sh "$INSTALL_SCRIPT" -b "$INSTALL_DIR" "v$REVIEWDOG_VERSION"`.

The finding asked for the download to be "verified" too. There is no checksum check; what limits the risk is that both URLs are already pinned to a fixed commit.


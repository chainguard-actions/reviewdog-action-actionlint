<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint/v1.84.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint/v1.84.0** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

The entrypoint script passes workflow-controlled inputs through eval: `eval "set -- ${INPUT_ACTIONLINT_FLAGS}"` (line 39) and `eval "set -- ${INPUT_REVIEWDOG_FLAGS}"` (line 54). These values come from inputs.actionlint_flags and inputs.reviewdog_flags. Any `$(...)`, backticks, `;`, `|` or `&` in them gets run as shell code in both the Docker and composite (dockerless) forms of the action. Split the flags without eval, for example with a plain word-splitting array or a safe parser that does not evaluate the value.

Locations:

- `entrypoint.sh:39`
- `entrypoint.sh:54`

### unsafe-shell (severity: high)

Remote content is piped straight into a shell: `curl -sSL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4f.../scripts/download-actionlint.bash | bash -s -- "$ACTIONLINT_VERSION"`. The dockerless composite action runs this script. Download the file first, check it, then run it as a separate step.

Locations:

- `scripts/install-actionlint.sh:18`

### unsafe-shell (severity: high)

Remote content is piped straight into a shell: `curl -sSL https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed74.../install.sh | sh -s -- -b "$INSTALL_DIR" "v$REVIEWDOG_VERSION"`. The dockerless composite action runs this script. Download the file first, check it, then run it as a separate step.

Locations:

- `scripts/install-reviewdog.sh:17`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/action.yml b/action.yml
index ab4c340..36edbf6 100644
--- a/action.yml
+++ b/action.yml
@@ -51,7 +51,7 @@ inputs:
     required: false
 runs:
   using: "docker"
-  image: 'docker://ghcr.io/reviewdog/action-actionlint:v1.84.0@sha256:3c8adaebc06d47c0e82c6895826e33d6e6a2a701a1a8fb7cf9c59e17d0c3c848'
+  image: "docker://ghcr.io/reviewdog/action-actionlint:v1.84.0@sha256:3c8adaebc06d47c0e82c6895826e33d6e6a2a701a1a8fb7cf9c59e17d0c3c848"
   entrypoint: /entrypoint.sh
 branding:
   color: red

```

Locations:

- `action.yml`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed entrypoint.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/entrypoint.sh b/entrypoint.sh
index c3455fd..dc6983f 100755
--- a/entrypoint.sh
+++ b/entrypoint.sh
@@ -1,7 +1,14 @@
-#!/bin/sh
+#!/bin/bash
 
 set -eu
 
+# Split a flags string into NUL-separated tokens honoring shell-style quoting
+# without evaluating anything (no command substitution / variable expansion).
+split_flags() {
+  printf '%s' "$1" | xargs -r true >/dev/null # fails on an unmatched quote
+  printf '%s' "$1" | xargs -r sh -c 'printf "%s\0" "$@"' sh
+}
+
 if [ "${RUNNER_DEBUG:-}" = "1" ] ; then
   set -x
 fi
@@ -33,11 +40,17 @@ export REVIEWDOG_GITHUB_API_TOKEN="${INPUT_GITHUB_TOKEN}"
 actionlint_out="$(mktemp)"
 trap 'rm -f "${actionlint_out}"' EXIT
 
-set +e
 # Re-split INPUT_ACTIONLINT_FLAGS following shell quoting rules so that
 # flag values containing spaces (e.g. -ignore="foo bar") survive intact.
-eval "set -- ${INPUT_ACTIONLINT_FLAGS}"
-actionlint -oneline "$@" > "${actionlint_out}"
+actionlint_args=()
+if [ -n "${INPUT_ACTIONLINT_FLAGS:-}" ]; then
+  printf '%s' "${INPUT_ACTIONLINT_FLAGS}" | xargs -r true >/dev/null
+  while IFS= read -r -d '' t; do actionlint_args+=("$t"); done \
+    < <(split_flags "${INPUT_ACTIONLINT_FLAGS}")
+fi
+
+set +e
+actionlint -oneline ${actionlint_args[@]+"${actionlint_args[@]}"} > "${actionlint_out}"
 actionlint_exit=$?
 set -e
 
@@ -51,7 +64,12 @@ fi
 
 # Re-split INPUT_REVIEWDOG_FLAGS following shell quoting rules so that flag
 # values containing spaces (e.g. -diff="git diff main") survive intact.
-eval "set -- ${INPUT_REVIEWDOG_FLAGS}"
+reviewdog_args=()
+if [ -n "${INPUT_REVIEWDOG_FLAGS:-}" ]; then
+  printf '%s' "${INPUT_REVIEWDOG_FLAGS}" | xargs -r true >/dev/null
+  while IFS= read -r -d '' t; do reviewdog_args+=("$t"); done \
+    < <(split_flags "${INPUT_REVIEWDOG_FLAGS}")
+fi
 
 while read -r r; do
   shellcheck_output=" shellcheck reported issue in this script: "
@@ -75,7 +93,7 @@ done < "${actionlint_out}" \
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
index 08dff34..8dbe4bc 100755
--- a/scripts/install-actionlint.sh
+++ b/scripts/install-actionlint.sh
@@ -14,5 +14,9 @@ else
   INSTALL_DIR=/usr/local/bin/
 fi
 
+DOWNLOAD_SCRIPT="$(mktemp)"
+trap 'rm -f "$DOWNLOAD_SCRIPT"' EXIT
+curl -sSfL -o "$DOWNLOAD_SCRIPT" https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4f0d039744455b87aef1c647fb8b66d37b/scripts/download-actionlint.bash
+
 cd "$INSTALL_DIR"
-curl -sSL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4f0d039744455b87aef1c647fb8b66d37b/scripts/download-actionlint.bash | bash -s -- "$ACTIONLINT_VERSION"
+bash "$DOWNLOAD_SCRIPT" "$ACTIONLINT_VERSION"

```

Locations:

- `scripts/install-actionlint.sh`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed scripts/install-reviewdog.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/scripts/install-reviewdog.sh b/scripts/install-reviewdog.sh
index bdb857a..220a781 100755
--- a/scripts/install-reviewdog.sh
+++ b/scripts/install-reviewdog.sh
@@ -14,4 +14,7 @@ else
   INSTALL_DIR=/usr/local/bin/
 fi
 
-curl -sSL https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed74df59de7ebfd9276afabd62ea2de4d7dd/install.sh | sh -s -- -b "$INSTALL_DIR" "v$REVIEWDOG_VERSION"
+INSTALL_SCRIPT="$(mktemp)"
+trap 'rm -f "$INSTALL_SCRIPT"' EXIT
+curl -sSfL -o "$INSTALL_SCRIPT" https://raw.githubusercontent.com/reviewdog/reviewdog/df70ed74df59de7ebfd9276afabd62ea2de4d7dd/install.sh
+sh "$INSTALL_SCRIPT" -b "$INSTALL_DIR" "v$REVIEWDOG_VERSION"

```

Locations:

- `scripts/install-reviewdog.sh`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, unsafe-shell, prior-fix

**Notes:**

I fixed all three findings and re-applied the four earlier fixes. I haven't run anything, so none of this is tested yet.

- **entrypoint.sh (script injection):** The two `eval "set -- ..."` lines that re-split `actionlint_flags` and `reviewdog_flags` are gone. Each value is now split into a bash array with a quote-aware `xargs` split that runs nothing. It still honours quotes as the old `eval` did, so a flag like `-ignore="foo bar"` stays one argument. If a quote is left unmatched, the script stops instead of quietly dropping the rest. An empty value adds no arguments.
- **Shebang change:** To use arrays, I changed the shebang from `/bin/sh` to `/bin/bash`. That's safe here: the Dockerfile already installs bash with `apk add bash`, and the dockerless version runs on GitHub runners, which have bash.
- **Install scripts (unsafe shell):** `install-actionlint.sh` and `install-reviewdog.sh` now download the installer to a temp file first (`curl -f`, so a failed download stops the script), then run it. The temp file is deleted on exit. I dropped the `-s --` that the old pipe form needed, so the version and `-b` arguments reach the installers exactly as before.
- **action.yml:** I re-applied the earlier change, which only switches the image line to double quotes. The image, tag and digest are the same as upstream's.

One thing to know: the main (Docker) action pulls upstream's prebuilt image and runs the `/entrypoint.sh` baked into it. My entrypoint fix therefore only takes effect in the dockerless version and in any image built from this repo's Dockerfile. Users of the main action still get upstream's original entrypoint, `eval` included.


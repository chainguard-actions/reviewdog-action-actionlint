<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint--dockerless/v1.84.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint--dockerless/v1.84.0** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation in the 'Run' step: the line `run: $ACTION_PATH/../entrypoint.sh` expands ACTION_PATH without quotes. ACTION_PATH is set in env from ${{ github.action_path }}, which is workflow-controlled data. Because the expansion is unquoted, the value is subject to word splitting and glob expansion. To fix it, quote the expansion: `run: "$ACTION_PATH/../entrypoint.sh"`.

Locations:

- `action.yml:85`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/dockerless/action.yml b/dockerless/action.yml
index 02496a0..640ef97 100644
--- a/dockerless/action.yml
+++ b/dockerless/action.yml
@@ -82,7 +82,7 @@ runs:
         INPUT_REVIEWDOG_FLAGS: ${{ inputs.reviewdog_flags }}
         INPUT_ACTIONLINT_FLAGS: ${{ inputs.actionlint_flags }}
       shell: bash
-      run: $ACTION_PATH/../entrypoint.sh
+      run: '"$ACTION_PATH/../entrypoint.sh"'
 
 branding:
   color: red

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, prior-fix

**Notes:**

I quoted the entrypoint path in the 'Run' step of action.yml. It is now run: '"$ACTION_PATH/../entrypoint.sh"', so the path can no longer be split into several words or expanded as a glob. This is the same change the previous harden made. Nothing else in the file was changed, and nothing was run to test it.


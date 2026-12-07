<!-- markdownlint-disable -->

# Hardening Report: reviewdog--action-actionlint--dockerless/v1.85.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **reviewdog--action-actionlint--dockerless/v1.85.0** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: in the 'Run' step, the env var ACTION_PATH (set from ${{ github.action_path }}) is expanded without quotes: `run: $ACTION_PATH/../entrypoint.sh`. An unquoted expansion goes through word splitting and glob expansion. Quote it: `run: "$ACTION_PATH/../entrypoint.sh"`.

Locations:

- `action.yml:89`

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

In action.yml's 'Run' step, I put double quotes around the script path: `run: '"$ACTION_PATH/../entrypoint.sh"'`. Without them the shell could split the path at spaces or expand glob characters in it. This is the same change the previous harden made, so it covers both findings. I didn't run the action to test it. Nothing else in the file needed changing: the other steps already quote their script paths.


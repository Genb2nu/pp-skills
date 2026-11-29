#!/bin/sh
# PostToolUse hook: after a Write or Edit of a canvas .pa.yaml file, checks the control names it
# added against our naming standard and reports wrong names to Claude. It never edits the file.
# The type prefixes are read from skills/pp-canvas/references/naming.md (the one source).
# Fails open: no awk, no file, no naming.md or any error -> exit 0 with no output.
command -v awk >/dev/null 2>&1 || exit 0
PP_HOOK_DIR=$(dirname "$0")
PP_NAMING_MD="$PP_HOOK_DIR/../skills/pp-canvas/references/naming.md"
export PP_NAMING_MD
awk -f "$PP_HOOK_DIR/check-control-names.awk" 2>/dev/null
exit 0

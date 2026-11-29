#!/bin/sh
# Tests the canvas control-name hook. Run from anywhere: sh plugins/pp-standards/hooks/tests/run-tests.sh
#   1. good / bad / edit samples in this folder give the expected result;
#   2. every .pa.yaml template in the repo gives no wrong names;
#   3. every YAML example in the plugin's markdown gives no wrong names, except examples marked "Bad:";
#   4. the hook stays silent for other files and when naming.md is missing (fails open).
# KEEP=1 keeps the temporary folder (wrapped markdown examples) for a look afterwards.
TESTS=$(cd "$(dirname "$0")" && pwd)
HOOK="$TESTS/../check-control-names.sh"
ROOT=$(cd "$TESTS/../../../.." && pwd)
TMP=$(mktemp -d)
[ -n "$KEEP" ] || trap 'rm -rf "$TMP"' EXIT
fails=0

# JSON string of a file's contents, quotes included
jstr() { awk 'BEGIN { ORS = ""; print "\"" } { sub(/\r$/, ""); gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); print $0 "\\n" } END { print "\"" }' "$1"; }
# Runs the hook as a Write of file $1
write() { printf '{"tool_name":"Write","tool_input":{"file_path":"%s"}}' "$1" | sh "$HOOK"; }
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
flagged() { printf '%s' "$1" | grep -o '\\n- [^(]* (line' | sed 's/^\\n- //; s/ (line$//'; }

# expect FILE-LABEL OUTPUT EXPECTED-NAMES... : the output flags exactly these names (none = must pass)
expect() {
    label=$1; out=$2; shift 2
    got=$(flagged "$out" | sort | tr '\n' '|')
    want=$(for n in "$@"; do echo "$n"; done | sort | tr '\n' '|')
    if [ "$got" = "$want" ]; then pass "$label"; else fail "$label"; echo "      expected: $want"; echo "      got:      $got"; echo "      output:   $out"; fi
}

echo "-- samples"
expect "good/scr_RequestDetails" "$(write "$TESTS/good/scr_RequestDetails.pa.yaml")"
expect "good/cmp_DataTile" "$(write "$TESTS/good/cmp_DataTile.pa.yaml")"
expect "bad/scr_RequestDetails" "$(write "$TESTS/bad/scr_RequestDetails.pa.yaml")" \
    Button1 btnSave btn_RD_Cancel RD_btn_submit RD_Spacer RD_button_Back HS_lbl_Title RD_ctl_ConfirmationModal "Container 2"
expect "bad/cmp_DataTile" "$(write "$TESTS/bad/cmp_DataTile.pa.yaml")" conh_Row HS_lbl_Header Label1 text_DataTileValue
expect "bad/scr_DataDashboard" "$(write "$TESTS/bad/scr_DataDashboard.pa.yaml")" DD_conv_Screen DD_dd_Status

# Edit of an existing app: only the names the edit added are checked; Button1, Label3, Container1 stay.
AFTER="$TESTS/edit/after.pa.yaml"
out=$(printf '{"tool_name":"Edit","tool_input":{"file_path":"%s","old_string":"x","new_string":%s},"tool_response":{"originalFile":%s}}' \
    "$AFTER" "$(jstr "$AFTER")" "$(jstr "$TESTS/edit/before.pa.yaml")" | sh "$HOOK")
expect "edit with originalFile" "$out" btnCancel
out=$(printf '{"tool_name":"Edit","tool_input":{"file_path":"%s","old_string":%s,"new_string":%s}}' \
    "$AFTER" "$(jstr "$TESTS/edit/before.pa.yaml")" "$(jstr "$AFTER")" | sh "$HOOK")
expect "edit without originalFile" "$out" btnCancel
out=$(printf '{"tool_name":"Write","tool_input":{"file_path":"%s","content":"x"},"tool_response":{"type":"update","originalFile":%s}}' \
    "$AFTER" "$(jstr "$TESTS/edit/before.pa.yaml")" | sh "$HOOK")
expect "overwrite with originalFile" "$out" btnCancel

echo "-- repo templates"
find "$ROOT/plugins" "$ROOT/templates" -name '*.pa.yaml' -not -path '*/hooks/tests/*' | sort > "$TMP/templates"
while IFS= read -r f; do
    out=$(write "$f")
    case "$out" in *'"decision"'*) fail "${f#$ROOT/}"; echo "      $out" ;; *) pass "${f#$ROOT/}  ${out:+(}$(printf '%s' "$out" | sed -n 's/.*check: \([0-9]*\) new.*/\1 names/p')${out:+)}" ;; esac
done < "$TMP/templates"

echo "-- YAML examples in markdown"
# Each yaml block becomes a .pa.yaml file. A fragment (a list of controls, or "cmp_X:" with Children) is
# placed under a screen or a component, as its names show. Label = the last text line before the block.
find "$ROOT/plugins" -name '*.md' -not -path '*/evals/*' | sort > "$TMP/mds"
m=0
while IFS= read -r md; do
    m=$((m + 1))
    awk -v dir="$TMP" -v src="${md#$ROOT/}" -v m="$m" '
        /^```yaml/ { n++; inb = 1; body = ""; next }
        inb && /^```/ { inb = 0; f = dir "/md" m "-blk" n ".pa.yaml"; print body > f; close(f); print f "\t" src " block " n "\t" label; next }
        inb { body = body $0 "\n"; next }
        /[^ \t]/ { label = $0 }
    ' "$md"
done < "$TMP/mds" > "$TMP/blocks"
while IFS='	' read -r f name label; do
    w="${f%.pa.yaml}-wrapped.pa.yaml"
    first=$(grep -v '^[[:space:]]*\(#.*\)\{0,1\}$' "$f" | head -n 1)
    case "$first" in
        Screens:*|ComponentDefinitions:*|App:*) cp "$f" "$w" ;;
        "- "[A-Z]*) { printf 'Screens:\n  scr_Example:\n    Children:\n'; sed 's/^/      /' "$f"; } > "$w" ;;
        "- "*)
            # component internals: the stem is the common start of the names after the type
            stem=$(grep -o '^ *- [a-z]*_[A-Za-z0-9]*:' "$f" | sed 's/^ *- [a-z]*_//; s/:$//' | awk '
                NR == 1 { s = $0; next } { while (index($0, s) != 1) s = substr(s, 1, length(s) - 1) } END { print s }')
            { printf 'ComponentDefinitions:\n  cmp_%s:\n    Children:\n' "$stem"; sed 's/^/      /' "$f"; } > "$w" ;;
        cmp_*) { printf 'ComponentDefinitions:\n'; sed 's/^/  /' "$f"; } > "$w" ;;
        *) continue ;;
    esac
    out=$(write "$w")
    case "$label" in
        Bad*) case "$out" in *'"decision"'*) pass "$name (Bad example, flagged: $(flagged "$out" | tr '\n' ' '))" ;; *) pass "$name (Bad example, no control names flagged)" ;; esac ;;
        *) case "$out" in *'"decision"'*) fail "$name"; echo "      $out" ;; *) [ -n "$out" ] && pass "$name" ;; esac ;;
    esac
done < "$TMP/blocks"

echo "-- fails open"
out=$(printf '{"tool_name":"Write","tool_input":{"file_path":"%s"}}' "$ROOT/README.md" | sh "$HOOK")
[ -z "$out" ] && pass "other file type: no output" || fail "other file type: $out"
out=$(write "$TMP/does-not-exist.pa.yaml")
[ -z "$out" ] && pass "missing file: no output" || fail "missing file: $out"
mkdir "$TMP/lonely" && cp "$TESTS/../check-control-names.sh" "$TESTS/../check-control-names.awk" "$TMP/lonely/"
out=$(printf '{"tool_name":"Write","tool_input":{"file_path":"%s"}}' "$TESTS/bad/cmp_DataTile.pa.yaml" | sh "$TMP/lonely/check-control-names.sh")
[ -z "$out" ] && pass "naming.md missing: no output" || fail "naming.md missing: $out"
out=$(printf 'not json' | sh "$HOOK"); code=$?
[ -z "$out" ] && [ "$code" = 0 ] && pass "bad input: no output, exit 0" || fail "bad input: $out ($code)"

echo
[ "$fails" = 0 ] && echo "All tests passed." || { echo "$fails test(s) failed."; exit 1; }

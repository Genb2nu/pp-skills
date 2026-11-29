# Control-name check for canvas .pa.yaml files. Run by check-control-names.sh; POSIX awk only.
# Input (stdin): the PostToolUse hook JSON. Environment: PP_NAMING_MD = path of pp-canvas naming.md.
#
# Checks only names this write added (names already in the file before stay as they are: when editing an
# existing app we keep its names), and only rules with no exceptions:
#   - a control on a screen is <Abbr>_<type>_<PascalName>; the abbreviation is not a type prefix and
#     matches the one the screen's other controls use; a component instance has type cmp;
#   - a control inside a component definition is <type>_<ComponentStem><Part>;
#   - common controls (containers, galleries, text, buttons, inputs ...) use a type prefix from naming.md.
# Not checked: screen and component names, children of forms and other controls Studio fills itself,
# component instances inside component definitions, the XX placeholder abbreviation of our templates.

{ JSON = JSON $0 "\n" }

END {
    # ---- hook input ----
    J = JSON
    gsub(/\\\\/, "\001", J)          # escaped backslash
    gsub(/\\"/, "\002", J)           # escaped quote
    nf = jstrings("file_path", fp)
    if (nf < 1) exit 0
    path = fp[1]
    if (tolower(path) !~ /\.pa\.yaml$/) exit 0
    tool = ""
    if (jstrings("tool_name", tn) > 0) tool = tn[1]
    gsub(/\\/, "/", path)
    shown = path; sub(/.*\//, "", shown)

    # names that were in the file before this write (originalFile), and words of the replaced text
    no = jstrings("originalFile", orig)
    for (i = 1; i <= no; i++) name_lines(orig[i], prior)
    nold = jstrings("old_string", olds)
    for (i = 1; i <= nold; i++) { name_lines(olds[i], prior); words(olds[i], prior) }
    # names written by an Edit / MultiEdit ("Name:" lines of the new text)
    nnew = jstrings("new_string", news)
    for (i = 1; i <= nnew; i++) name_lines(news[i], added)

    # ---- type prefixes from naming.md ----
    md = ENVIRON["PP_NAMING_MD"]; gsub(/\\/, "/", md)
    npre = 0; intable = 0
    while ((getline line < md) > 0) {
        sub(/\r$/, "", line)
        if (line ~ /^### / && line ~ /type prefix/) { intable = 1; continue }
        if (intable && line ~ /^#/) break
        if (intable && line ~ /^\|/) {
            while (match(line, /`[a-z]+`/)) {
                p = substr(line, RSTART + 1, RLENGTH - 2)
                if (!(p in PREFIX)) { PREFIX[p] = 1; npre++; prelist = prelist (npre > 1 ? " " : "") p }
                line = substr(line, RSTART + RLENGTH)
            }
        }
    }
    close(md)
    if (npre == 0) exit 0

    # Control types whose every use has a prefix in the table (anything else may carry its own type word)
    split("GroupContainer Gallery ModernText Text Label Classic/Label ModernButton Button Classic/Button " \
          "Image Classic/Image Icon Classic/Icon HtmlViewer Classic/HtmlViewer Rectangle Classic/Rectangle " \
          "ModernTextInput TextInput Classic/TextInput ModernDropdown DropDown Classic/DropDown " \
          "ModernCombobox ComboBox Classic/ComboBox ModernDatePicker DatePicker Classic/DatePicker " \
          "ModernCheckbox CheckBox Classic/CheckBox ModernToggle Toggle Classic/Toggle ModernRadio Radio " \
          "Classic/Radio ModernSlider Slider Classic/Slider Timer Classic/Timer Form CanvasComponent", fk, " ")
    for (i in fk) FAMILY[fk[i]] = 1

    # ---- parse the file as written ----
    nc = 0; sp = 0; bs = 0; lineno = 0
    while ((getline line < path) > 0) {
        lineno++
        sub(/\r$/, "", line)
        if (bs) {
            if (line ~ /^[ \t]*$/) continue
            if (match(line, /[^ ]/) - 1 > bsind) continue
            bs = 0
        }
        if (line ~ /^[ \t]*(#.*)?$/ || line ~ /^(---|\.\.\.)/) continue
        ind = match(line, /[^ ]/) - 1
        isitem = 0
        if (line ~ /^ *- /) {
            isitem = 1
            rest = substr(line, ind + 2); sub(/^ +/, "", rest)
            col = length(line) - length(rest)
        } else { rest = substr(line, ind + 1); col = ind }
        while (sp > 0 && st_col[sp] >= col) sp--
        if (!match(rest, /:([ \t]|$)/)) continue
        key = substr(rest, 1, RSTART - 1); val = substr(rest, RSTART + 1)
        sub(/^[ \t]+/, "", val); sub(/[ \t]+$/, "", val)
        if (val ~ /^#/) val = ""
        if (key ~ /^'.*'$/ || key ~ /^".*"$/) key = substr(key, 2, length(key) - 2)
        ctl = 0
        if (isitem && sp > 0 && st_key[sp] == "Children" && val == "") {
            ctl = ++nc
            c_name[nc] = key; c_line[nc] = lineno; c_kind[nc] = ""
            c_sec[nc] = st_key[1]; c_owner[nc] = (sp >= 2 ? st_key[2] : "")
            c_skip[nc] = 0
            for (k = sp; k >= 1; k--) {
                a = st_ctl[k]
                if (!a) continue
                if (c_skip[a] || (c_kind[a] != "" && c_kind[a] !~ /Container|Gallery/)) c_skip[nc] = 1
            }
        }
        if (key == "Control" && sp > 0 && st_ctl[sp]) c_kind[st_ctl[sp]] = val
        sp++; st_col[sp] = col; st_key[sp] = key; st_ctl[sp] = ctl
        if (val ~ /^[|>][-+0-9]*$/) { bs = 1; bsind = ind }
    }
    close(path)
    if (nc == 0) exit 0

    # ---- which names to check ----
    whole = (tool != "Edit" && tool != "MultiEdit")
    nchk = 0
    for (i = 1; i <= nc; i++) {
        n = c_name[i]
        CAND[i] = 0
        if (n in prior) continue
        if (!whole && !(n in added)) continue
        if (c_skip[i]) continue
        if (c_sec[i] == "ComponentDefinitions" && c_kind[i] == "CanvasComponent") continue
        if (c_sec[i] != "Screens" && c_sec[i] != "ComponentDefinitions") continue
        CAND[i] = 1; nchk++
    }
    if (nchk == 0) exit 0

    # The abbreviation of each screen: the one its existing controls use, or else the one most of the new
    # names use. The XX placeholder of our templates is ignored.
    for (i = 1; i <= nc; i++) {
        if (c_sec[i] != "Screens" || c_skip[i]) continue
        if (!screen_shape(c_name[i])) continue
        ab = c_name[i]; sub(/_.*/, "", ab)
        if (ab == "XX") continue
        o = c_owner[i]
        if (CAND[i]) {
            if (!((o SUBSEP ab) in NEWCNT)) newabs[o] = newabs[o] (newabs[o] == "" ? "" : ", ") ab
            NEWCNT[o, ab]++
        } else if (!((o SUBSEP ab) in OLDAB)) { OLDAB[o, ab] = 1; oldcnt[o]++; oldab[o] = ab }
    }
    for (k in NEWCNT) {
        split(k, kk, SUBSEP); o = kk[1]
        if (NEWCNT[k] > best[o]) { best[o] = NEWCNT[k]; bestab[o] = kk[2]; tie[o] = 0 }
        else if (NEWCNT[k] == best[o]) tie[o] = 1
    }

    # ---- check ----
    nbad = 0; out = ""
    for (i = 1; i <= nc; i++) {
        if (!CAND[i]) continue
        n = c_name[i]; o = c_owner[i]; msg = ""
        if (c_sec[i] == "Screens") {
            want = ""
            if (oldcnt[o] == 1) want = oldab[o]
            else if (oldcnt[o] == 0 && !tie[o]) want = bestab[o]
            if (!screen_shape(n)) {
                msg = "expected <Abbr>_<type>_<PascalName>, e.g. " (want == "" ? "RD" : want) "_btn_Submit"
            } else {
                split(n, part, "_"); ab = part[1]; ty = part[2]
                if (tolower(ab) in PREFIX)
                    msg = "the screen abbreviation " ab " equals the type prefix " tolower(ab) "; add the next letter of the screen name's first word"
                else if (ab != "XX" && want != "" && ab != want)
                    msg = "the other controls on " o " use " want "_; a screen has one abbreviation"
                else if (ab != "XX" && oldcnt[o] == 0 && tie[o])
                    msg = "controls on " o " use several abbreviations (" newabs[o] "); a screen has one abbreviation"
                else if (c_kind[i] == "CanvasComponent" && ty != "cmp")
                    msg = "a component instance has type cmp: " ab "_cmp_" part[3]
                else if ((c_kind[i] in FAMILY) && !(ty in PREFIX))
                    msg = ty " is not one of our type prefixes"
            }
        } else {
            stem = o
            if (stem !~ /^cmp_/) continue
            sub(/^cmp_/, "", stem)
            if (n !~ /^[a-z]+_/ || index(n, "_" stem) != index(n, "_") || substr(n, index(n, "_") + 1 + length(stem)) !~ /^([A-Z0-9][A-Za-z0-9]*)?$/)
                msg = "inside " o " expected <type>_" stem "<Part> with no screen abbreviation, e.g. lbl_" stem "Title"
            else {
                ty = n; sub(/_.*/, "", ty)
                if ((c_kind[i] in FAMILY) && !(ty in PREFIX)) msg = ty " is not one of our type prefixes"
            }
        }
        if (msg != "") { nbad++; out = out "\n- " n " (line " c_line[i] "): " msg }
    }

    if (nbad == 0) {
        printf "{\"systemMessage\": %s}\n", jq("Canvas naming check: " nchk " new control name" (nchk == 1 ? "" : "s") " in " shown " follow our naming standard.")
        exit 0
    }
    reason = "Canvas naming check: " nbad " of " nchk " new control name" (nchk == 1 ? "" : "s") " in " shown \
             " break our naming standard (pp-canvas skill, references/naming.md). Rename each one in the file," \
             " and every formula that refers to it. The <Name> part says what the control is for (RD_btn_Submit," \
             " not RD_btn_Button1):" out \
             "\nType prefixes: " prelist "."
    printf "{\"decision\": \"block\", \"reason\": %s}\n", jq(reason)
    exit 0
}

# Every JSON string value of "key" in J, unescaped, into arr[1..n]; returns n.
function jstrings(key, arr,    n, rest, pre, v, e) {
    n = 0; rest = J
    while (match(rest, "\"" key "\"[ \t\r\n]*:[ \t\r\n]*\"")) {
        pre = (RSTART > 1) ? substr(rest, RSTART - 1, 1) : "{"
        rest = substr(rest, RSTART + RLENGTH)
        if (pre !~ /[{, \t\r\n]/) continue
        e = index(rest, "\"")
        if (e == 0) break
        v = substr(rest, 1, e - 1); rest = substr(rest, e + 1)
        gsub(/\\n/, "\n", v); gsub(/\\r/, "", v); gsub(/\\t/, "\t", v); gsub(/\\\//, "/", v)
        gsub(/\\u[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]/, "?", v); gsub(/\\[bf]/, "", v)
        gsub(/\002/, "\"", v); gsub(/\001/, "\\", v)
        arr[++n] = v
    }
    return n
}

# Adds the key of every "- Name:" or "Name:" line with no value in text to set.
function name_lines(text, set,    m, L, i, k) {
    m = split(text, L, "\n")
    for (i = 1; i <= m; i++) {
        k = L[i]; sub(/\r$/, "", k); sub(/[ \t]+#.*$/, "", k)
        if (k !~ /:[ \t]*$/) continue
        sub(/:[ \t]*$/, "", k); sub(/^[ \t]*(-[ \t]+)?/, "", k)
        if (k ~ /^'.*'$/ || k ~ /^".*"$/) k = substr(k, 2, length(k) - 2)
        if (k != "") set[k] = 1
    }
}

# Adds every identifier-like word of text to set.
function words(text, set,    m, W, i) {
    gsub(/[^A-Za-z0-9_]+/, " ", text)
    m = split(text, W, " ")
    for (i = 1; i <= m; i++) set[W[i]] = 1
}

function screen_shape(n) { return n ~ /^[A-Z][A-Za-z0-9]*_[a-z]+_[A-Z][A-Za-z0-9]*$/ }

function jq(s) {
    gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/\t/, "\\t", s); gsub(/\r/, "", s); gsub(/\n/, "\\n", s)
    return "\"" s "\""
}

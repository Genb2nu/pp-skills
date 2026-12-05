# Canvas naming

## Contents
- Screens and screen abbreviations
- Controls and type prefixes
- Variables, collections and scoped names
- Named formulas, functions, parameters and types
- Components

---

## Screens

### Screens are named `scr_PascalCase`
Screens sort together in the tree and can never be confused with a control or component.

Good: `scr_Home`, `scr_RequestDetails`, `scr_ApprovalDashboard`
Bad: `Screen1`, `HomeScreen`, `scrHome`

### Every screen has a short abbreviation used in its control names
- **One-word screen:** first letter + `S` (for "Screen"). `scr_Home` → `HS`, `scr_Splash` → `SS`, `scr_FAQ` → `FS`, `scr_Maintenance` → `MS`.
- **Multi-word screen:** uppercase initials of the words, no `S`. `scr_RequestDetails` → `RD`, `scr_ApprovalDashboard` → `AD`, `scr_NonAuthorized` → `NA`.
- **Unique in the app, and never equal to a control type prefix.** If initials clash with a type prefix or another screen, add the next letter of the first word: `scr_DataDashboard` would be `DD`, which clashes with the `dd` drop down prefix, so it becomes `DaD`.
- List every screen and its abbreviation in the `//-----Screen Abbreviations-----//` comment section of `App.Formulas`.

Why: the abbreviation keeps every control name unique app-wide and shows where a control lives. A clash such as `DD_dd_Status` is unreadable.

---

## Controls

### Controls on a screen are `<Abbr>_<type>_<PascalName>`
Good: `RD_btn_Submit`, `HS_conv_Body`, `AD_galv_Requests`
Bad: `btnSubmit`, `Button1`, `RD_Submit` (no type), `btn_RD_Submit` (wrong order), `RD_btn_submit` (not PascalCase)

### Controls inside a component are `<type>_<ComponentStem><Part>`, with no screen abbreviation
Studio requires every control name to be unique across the whole app, including controls inside components: two components that both contain `lbl_Title` do not compile ("An entity with name … already exists"). The component's name without `cmp_` makes the name unique. A component is used on many screens, so a screen abbreviation inside it is always wrong.

Good: `lbl_DataTileHeader` and `conh_DataTileRow` in `cmp_DataTile`; `img_PieChart` in `cmp_PieChart`
Bad: `lbl_Title` (clashes with the next component that has a title), `RD_lbl_Title` inside `cmp_Modal`

### Use the canonical type prefix

| Control | Prefix | Control | Prefix |
|---|---|---|---|
| Container, auto-layout vertical | `conv` | Text / label | `lbl` |
| Container, auto-layout horizontal | `conh` | Button | `btn` |
| Container, manual layout | `con` | Icon | `ico` |
| Gallery, vertical | `galv` | Image | `img` |
| Gallery, horizontal | `galh` | HTML text | `htm` |
| Gallery, flexible height | `galf` | Rectangle / shape | `shp` |
| Text input | `txt` | Drop down | `dd` |
| Combo box | `cbo` | Date picker | `dtp` |
| Check box | `chk` | Toggle | `tgl` |
| Radio | `rdo` | Slider | `sld` |
| Timer | `tmr` | Form | `frm` |
| Component instance | `cmp` | | |

The prefix names the role, not the control family: `lbl` is used for any text control.

The plugin's naming hook reads its prefix list from this table: change a prefix here and the hook follows. Keep the heading's words "type prefix" and the prefixes in backticks.

### `conv` and `conh` match the container's actual direction
A container named `conv` lays out vertically and `conh` horizontally. When a container's direction switches between phone and desktop, name it after its desktop direction.

Bad: `HS_conv_Header` on a horizontal container.

### Never leave a default name
Every control, including spacers and hidden helpers, gets a real name.

Good: `HS_shp_Spacer`, `RD_lbl_IsDirtyIndicator`
Bad: `Text1`, `Container2`, `Circle1`, `Button3_1`, `RD_Spacer` (no type)

---

## Variables

### Variables: `gbl` global, `ctx` context, `col` collection, then PascalCase
Booleans read as a state or question: `Is…`, `Show…`, `Has…`.

Good: `gblSelectedRequest`, `ctxShowConfirmationModal`, `ctxIsItemSelected`, `colUserRoles`
Bad: `varRequest` on a screen, `locShowModal`, `SelectedRequest`, `showModal`, `collectionRoles`

### Inside a component, variables are `var` + PascalCase
Inside a component, variables are created with `Set` (components don't support `UpdateContext`); they are scoped to the component instance, so they are prefixed `var` (e.g. `varIsDismissed`). `gbl` and `ctx` are for screens and the app; seeing one inside a component would suggest it reaches outside the instance.

Good: `Set(varIsDismissed, true)` in `cmp_Alert`
Bad: `Set(gblIsDismissed, true)` inside a component

### `With()` names and `As` aliases start with `tmp`
Good:
```powerfx
With({tmpApprover: LookUp(Approvers, User = fxUser.User)}, …)
ForAll(colApprovals As tmpApproval, …)
```
Bad: `With({a: …})`, `ForAll(colApprovals As x, …)`

Exception: chart and SVG geometry uses short, commented names (`vbW`, `Scale`, `Data`), as `pp-canvas-visuals` → `references/charts.md` shows; a formula of nested geometry layers is unreadable with `tmp` on every name.

### A collection or context variable that belongs to one screen may carry its abbreviation
Use it when two screens hold a similar value: `colADRequestsByStatus`, `ctxADTotalRequests`.

---

## App-level definitions

### Named formulas `fx`, functions `fn`, parameters `scp`, types `type`
Functions always declare their return type. Behaviour functions return `Void`, except saves (`fnSave<Thing>`) and logging (`fnPatchError`), which return `Boolean`: `true` when the write worked.

Good:
```powerfx
fxIsUserAdmin = fxAppDefaults.Roles.Admin in colUserRoles.Name;
fnSaveApproval(scpRequestId: GUID, scpDecision: Text): Boolean = { … };
typeValidationError := Type([{Key: Text, ErrorMessage: Text, IsError: Boolean}]);
```
Bad: `IsAdmin = …`, `SaveApproval(id, decision) = …`, `fnPatchError(ErrorMessage: Text)` (unprefixed parameter)

---

## Components

### Components are `cmp_PascalCase`; instances are `<Abbr>_cmp_<PascalName>`
Good: component `cmp_Modal`, instance `RD_cmp_ConfirmationModal`
Bad: `cmpStatusChart`, `Button Component_1`, `RD_cmp_Modal_1`

Custom property naming is in the `pp-canvas-components` skill.

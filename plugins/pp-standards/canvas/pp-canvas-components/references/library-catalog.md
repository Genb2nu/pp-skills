# Component library catalog

Read this only when the project uses the team component library (`AGENTS.md` → *Design* → Component library `yes`).

What the team's component library already provides. **In a project that uses the library, check here before building anything.** Import from the library; build new only when nothing here fits (see [using-a-component.md](using-a-component.md#deciding-to-build-one)).

**Follow the project's design.** The library carries one look. Use it when the project's design is that look, or when the project has chosen it; a project with its own design builds its controls to that design, with the same contract, theme and naming rules. The project's `AGENTS.md` records which (*Design* → Component library); if it doesn't say, ask the user. Never assume every app uses the library.

Every component below takes `AppTheme` (pass `fxTheme`) and `ComponentStyle` unless stated otherwise; those two are not repeated in the tables. The tables say which component to use and how our team wires it. Before setting properties on an instance, take the property list and the creation keywords (`Control`, `ComponentName`, `ComponentLibraryUniqueName`) from `describe_control`, as Microsoft's `canvas-app` skill describes; where it differs from a table here, `describe_control` wins — then update this catalog. `{{PREFIX}}_<componentlibraryname>` in the examples is a placeholder for that value, never a name to type.

Some library components predate this contract (e.g. `Events`/`ButtonParam`, `LeftIconOnSelect`, Datepicker `SelectedDate` as Text, `cmp_LoadingSpinner` without `AppTheme`). Use them as written; new components follow the contract. Set every input `describe_control` lists as Required. Older components need their `ComponentStyle` (and `cmp_Modal` its `ButtonTypeStyles`): paste the default record from an instance inserted in Studio (then sync) and change only what you need; left blank, `cmp_Button` renders 0 × 0 and `cmp_MenuHeader` 0 high, and the screen still compiles.

The app passes its one `fxTheme` to every instance (`AppTheme: =fxTheme`). It must hold every token the library's `AppTheme` expects, including older token names a library version still reads; extra project tokens are fine. Never build a second theme record for the library. If `compile_canvas` fails with an "unexpected error" that names no control, work through the checklist in the [theme reference](theme.md#must-one-fxtheme-per-app-passed-straight-to-every-component): a missing library token, an empty `={}` or `=Blank()` record input, a table input with different columns.

## Contents

- [Choosing a component](#choosing-a-component) (incl. when the library is not in the app)
- [Actions and feedback](#actions-and-feedback): Button, Alert, Modal, LoadingSpinner
- [Inputs](#inputs): TextInput, Dropdown, Datepicker, FormField, SearchBar, SwitcherButton
- [Navigation and structure](#navigation-and-structure): MenuHeader, SubPageHeader, Tabs, Stepper, Accordion, Greetings

---

## Choosing a component

### When the library is not in the app, ask; build stand-ins only if it is unavailable
This applies when the project uses the library (above). `list_controls` / `describe_control` show whether the library components are in the app. If they are not, ask the user to import the component library in Studio and wait. Only when the user says it is unavailable (a demo app, no access yet), build with standard controls, so the screen still works and the swap later is mechanical:
- put a `// TODO: replace with library cmp_<Name>` comment in a formula of each stand-in (Studio drops YAML `#` comments);
- give each stand-in a width budget: a native `ModernButton` keeps a 96 × 32 default that clips any label of two words or more (Microsoft's `references/QAChecks.md` `QACHK-ACTION-LABEL-FIT`);
- list the stand-ins in your reply.

Good:
```yaml
- XX_btn_OpenDetails:
    Control: ModernButton
    Properties:
      Text: =fxAppDefaults.Strings.Buttons.ViewDetails
      OnSelect: |-
        =// TODO: replace with library cmp_Button
        UpdateContext({ctxShowDetailsModal: true})
      Width: =If(fxIsMobileLayout, Parent.Width, fxAppDefaults.Layout.ButtonWidth)
```
`ButtonWidth` and `ViewDetails` are the project's own entries in `fxAppDefaults`.

Bad: stopping the whole build over one button, or a native button with no comment and its default width.

| You need… | Use |
|---|---|
| any visible button (outside a gallery row) | `cmp_Button` |
| a button or select target inside a gallery row | a native button styled with `fxTheme` tokens — components can't go in a gallery |
| a page-level message that stays until dismissed | `cmp_Alert` (transient feedback: `Notify`) |
| a status badge or pill | no library component — badges usually sit in gallery rows, where components can't go. Build a pill container and label as `pp-canvas-visuals` describes, coloured from the status ramps (tint fill; text the darkest step that reaches 4.5:1 on it, theme reference) through the status-to-colour map (theme reference, "Use status ramps only for status"); not `ModernBadge` with `ThemeColor`. Outside galleries, a badge used on two or more screens becomes the app component `cmp_StatusBadge` (`pp-canvas-visuals`) |
| attaching or showing a photo or a file on a record | no library component — our apps build an app component for it (`cmp_Attachment`: the control that adds one, the list of what is attached, removing one). A design that needs photos records it in the handover's *Components* table as a new component, with where it repeats |
| a chart (pie, donut, grouped or stacked bar) | no library component — `cmp_PieChart`, `cmp_GroupedBarChart` and `cmp_StackedBarChart` are app components, built in each app that needs them from `pp-canvas-visuals` (charts reference) |
| a confirmation or dialog | `cmp_Modal` |
| a dialog that shows a list or table | `cmp_Modal` with a gallery in its body slot; a new component only when the same dialog repeats across apps |
| a blocking "working…" overlay | `cmp_LoadingSpinner` |
| single-line, multi-line or password text entry | `cmp_TextInput` |
| pick one from a short fixed list | `cmp_Dropdown` |
| a date | `cmp_Datepicker` |
| a labelled field around a control the library does not wrap (combo box, radio, checkbox group) | `cmp_FormField` |
| search over a gallery | `cmp_SearchBar` |
| switch between two or three views or filters | `cmp_SwitcherButton` |
| switch between content panels on one screen | `cmp_Tabs` |
| top-level app navigation | `cmp_MenuHeader` |
| title and back action on a detail screen | `cmp_SubPageHeader` |
| progress through a multi-step process | `cmp_Stepper` |
| expandable question/answer or sections | `cmp_Accordion` |
| a personalised welcome on the landing screen | `cmp_Greetings` |

---

## Actions and feedback

### `cmp_Button`
Every visible button in a library project. Variants come from `ButtonTypes`, so all buttons share one look.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Text` | Input | Text | label |
| `ButtonType` | Input | Text | set from `Self.ButtonTypes` |
| `ButtonTypes` | Output | Record | `PrimaryFilled`, `PrimaryOutline`, `SecondaryFilled`, `SecondaryOutline`, `Danger` |
| `Icon` | Input | Text | `fnOverrideSVGColor(fxSVG.<Name>, fxTheme.Colors.<Token>)`, a built-in icon name or an app image; `""` for none |
| `IconPlacement` | Input | Text | set from `Self.IconPlacementTypes`; blank for none |
| `IconPlacementTypes` | Output | Record | `Left`, `Right` |
| `DisplayMode` | Input | — | pass `DisplayMode.Edit` / `DisplayMode.Disabled` |
| `CalculatedButtonWidth` / `CalculatedButtonHeight` | Output | Number | size from content; bind the instance's `Width` / `Height` to them for fit-to-text buttons |
| `OnSelect` | Event | | |

```powerfx
ButtonType: =Self.ButtonTypes.PrimaryFilled
Width: =Self.CalculatedButtonWidth
DisplayMode: =If(IsEmpty(Filter(ctxValidationErrors, IsError)), DisplayMode.Edit, DisplayMode.Disabled)
```

### `cmp_Alert`
Inline, page-level information that stays until dismissed. Not for save confirmations — use `Notify`.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `AlertType` / `AlertTypes` | Input / Output | Text / Record | `Information`, `Success`, `Warning`, `Error` |
| `HeaderText`, `BodyText` | Input | Text | text from `fxAppDefaults` or config |
| `DismissType` / `DismissTypes` | Input / Output | Text / Record | `Close` (hide), `Collapse` (keep header), `None` |
| `DefaultDismissValue` | Input | Boolean | start dismissed |
| `MaxBodyHeight` | Input | Number | body scrolls beyond this |
| `IsDismissed` | Output | Boolean | |
| `ComponentHeight` | Output | Number | bind the instance's `Height` |
| `OnDismiss` | Event | | |

### `cmp_Modal`
Dialogs and confirmations. Place inside a full-screen container that is the last child of the screen, visible on `ctxShow<Name>Modal`; content comes from `ctx<Name>ModalDetails`. Size the instance from that wrapper by name (`Width: =XX_con_<Name>Modal.Width`, `Height: =XX_con_<Name>Modal.Height`), never `Parent.Width` / `Parent.Height`, which render it at 500 × 200 in the top-left corner (`pp-canvas` → `references/screens-and-layout.md`, *Modals*). The confirmation modal uses `ctxShowConfirmationModal` and `ctxConfirmationModalDetails = {ModalTitle, ModalBody, Buttons}`. It raises `Events` with the parameter `ButtonParam` (it predates the `On<Event>` contract); consume it as written.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Title`, `Subtitle` | Input | Text | |
| `Buttons` | Input | Table | rows of `Label`, `EventParameter` (an `fxEnum.ModalActions` member), `Style` (from the instance's `ButtonTypes`), `DisplayMode` |
| `ButtonTypes` | Output | Record | `Filled`, `Outline`, `Danger` |
| `ButtonTypeStyles` | Input | Table | per-type styling; start from the default table pasted from a Studio-inserted instance; theme tokens only |
| `Events` | Event | | parameter `ButtonParam` = the pressed button's `EventParameter`; switch on `fxEnum` values, end with `Self.Close()` |
| `OnClose` | Event | | reset `ctxShow<Name>Modal` (and `ctxShowLoading`) |
| `Close` | Action | | |
| `EnableCloseIcon`, `EnableCloseFromSelectingOverlay` | Input | Boolean | set both `false` for a decision the user must make |
| `ModalWidth` | Input | Number | `If(fxIsMobileLayout, XX_con_<Name>Modal.Width, fxAppDefaults.Layout.ModalMaxWidth)` |
| `BodyContentHeight` | Input | Number | height of the screen control placed in the body |
| `BodyContentX`, `BodyContentY`, `BodyContentWidth` | Output | Number | position the body control from these |

`ModalBody` has no modal input: a screen text control in the body slot shows it (`X`/`Y`/`Width` from `BodyContentX`/`BodyContentY`/`BodyContentWidth`; pass its height to `BodyContentHeight`). The modal paints `fxTheme.Colors.ModalBG` behind itself; the wrapper container has no fill. Full pattern: `pp-canvas` → `references/screens-and-layout.md` (*Modals*; *Navigation* for the Stay / Leave modal) and `templates/screen-skeleton.pa.yaml`.

```yaml
AppTheme: =fxTheme
ComponentStyle: |-
  =// TODO: paste cmp_Modal's default ComponentStyle record (Studio-inserted instance, then sync)
ButtonTypeStyles: |-
  =// TODO: paste cmp_Modal's default ButtonTypeStyles table (Studio-inserted instance, then sync)
Title: =ctxConfirmationModalDetails.ModalTitle
Subtitle: =""
Buttons: =ctxConfirmationModalDetails.Buttons
EnableCloseIcon: =false
EnableCloseFromSelectingOverlay: =false
ModalWidth: =If(fxIsMobileLayout, XX_con_ConfirmationModal.Width, fxAppDefaults.Layout.ModalMaxWidth)
BodyContentHeight: =XX_lbl_ConfirmationBody.Height
Width: =XX_con_ConfirmationModal.Width
Height: =XX_con_ConfirmationModal.Height
Events: |-
  =Switch(ButtonParam,
      fxEnum.ModalActions.Confirm,
          UpdateContext({ctxShowLoading: true});
          If(fnSave<Thing>(ctx<Thing>), UpdateContext({ctxIsDirty: false}); Select(XX_btn_RefreshData));
          UpdateContext({ctxShowLoading: false}),
      fxEnum.ModalActions.Leave, Select(XX_btn_Leave),
      fxEnum.ModalActions.Cancel, false
  ); Self.Close()
OnClose: |-
  =UpdateContext({ctxShowConfirmationModal: false, ctxShowLoading: false})
```

### `cmp_LoadingSpinner`
Blocking overlay while the screen loads or saves. One per screen, last child, full screen. Takes no `AppTheme`; pass the overlay colour from the theme.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `BackgroundColor` | Input | Color | `fxTheme.Colors.SpinnerBG` |
| `SpinnerImage` | Input | Image | `fxSpinnerImage` (the app's themed spinner SVG) |
| `SpinnerSize` | Input | Number | `fxAppDefaults.Layout.SpinnerSize` |

Set `Visible: =ctxShowLoading`.

---

## Inputs

All input components show a label, a mandatory marker and an error message. The screen decides the message (`fnValidate*` → `ctxValidationErrors`); the component displays it. Bind the instance's `Height` to `ComponentHeight` so the error message has room.

Shared properties on `cmp_TextInput`, `cmp_Dropdown`, `cmp_Datepicker`, `cmp_FormField`:

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Label` | Input | Text | |
| `IsMandatory` | Input | Boolean | shows the marker only; the screen enforces it |
| `ErrorMessage` | Input | Text | `""` hides it |
| `DisplayMode` | Input | — | `DisplayMode.Edit` / `.View` / `.Disabled` |
| `InputFieldHeight` | Input | Number | |
| `ComponentHeight` | Output | Number | |

```powerfx
ErrorMessage: =LookUp(ctxValidationErrors, Key = fxEnum.<Thing>Fields.<Field> && IsError).ErrorMessage
Height: =Self.ComponentHeight
```

### `cmp_TextInput`

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Default` | Input | Text | |
| `HintText` | Input | Text | placeholder |
| `InputMode` / `InputModes` | Input / Output | Text / Record | single line, multiline, password |
| `InputMaxLength` | Input | Number | `0` = no limit |
| `Text` | Output | Text | current value |
| `OnChange`, `OnSelect` | Event | | |
| `Focus` | Action | | |

### `cmp_Dropdown`

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Options` | Input | Table | single-column table of values |
| `Default` | Input | Text | |
| `AllowEmptySelection` | Input | Boolean | |
| `SelectedText` | Output | Text | |
| `OnChange`, `OnSelect` | Event | | |

### `cmp_Datepicker`

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Default` | Input | DateAndTime | |
| `DateFormat` | Input | Text | pass `fxAppDefaults.DateFormat.ShortDate` |
| `HintText` | Input | Text | |
| `AllowManualInputOfDate` | Input | Boolean | `false` = picker only |
| `StartYear`, `EndYear` | Input | Number | range shown |
| `StartOfWeek` | Input | Number | `StartOfWeek.Monday` etc. |
| `UseModernDatepicker` | Input | Boolean | |
| `SelectedDate` | Output | Text | wrap in `DateValue()` before saving or comparing |
| `OnChange`, `OnSelect` | Event | | |

### `cmp_FormField`
Label, mandatory marker and error message around a screen control the library does not wrap. Place the screen control over the field area using the outputs.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `FieldContentX`, `FieldContentY`, `FieldContentWidth` | Output | Number | position the wrapped control from these |
| `OnComponentReset` | Event | | reset the wrapped control, e.g. `Reset(XX_cbo_Category)` |

### `cmp_SearchBar`
Search box with search/clear icon. Feed `SearchText` into a delegable gallery filter.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `DefaultText`, `HintText` | Input | Text | |
| `Icon` | Input | Text | default switches between search and dismiss |
| `SearchText` | Output | Text | |
| `OnChange`, `OnSelect`, `OnIconSelect` | Event | | default `OnIconSelect` focuses or clears |
| `Clear`, `Focus` | Action | | |

```powerfx
Items: =Filter({{APP}}_Requests, StartsWith(Title, XX_cmp_Search.SearchText))
```

### `cmp_SwitcherButton`
Segmented switch for two or three views or filters (all / completed / open; card / list). Not for a yes/no field — use a toggle.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Options` | Input | Table | rows of `Value`, `Label`, `Icon` (`""` for none) |
| `DefaultValue` | Input | Text | a `Value` from `Options` |
| `OptionWidth` | Input | Number | width of each option |
| `OnChange` | Event | | |

Use `cmp_SwitcherButton` for new work; the older `cmp_Switcher` does not take `AppTheme` and does not follow the theme.

---

## Navigation and structure

### `cmp_MenuHeader`
The app's main header and navigation menu. When the design uses the library header: one per main screen.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `MenuItems` | Input | Table | `fxCurrentUserMenuItems`: filtered by `IsVisible` and shaped with `ShowColumns` to exactly `MenuName`, `MenuIcon`, `TargetScreen`, `TargetLink` |
| `DisplayedMenuItem` | Input | Record | this screen's row: `LookUp(fxCurrentUserMenuItems, MenuName = fxEnum.MenuNames.<Screen>)` |
| `MaxExpandedHeight` | Input | Number | `fxAppDefaults.Layout.MenuMaxExpandedHeight` |
| `SelectedMenu` | Output | Record | |
| `IsExpanded` | Output | Boolean | |
| `ComponentHeight` | Output | Number | |
| `OnChange` | Event | | set `gblSelectedMenu`, then navigate or launch the link |

The component does not filter by role; pass `fxCurrentUserMenuItems`. Each screen sets its own `DisplayedMenuItem`, so the header shows the right item from the first visit:

```yaml
DisplayedMenuItem: |-
  =// Blank (an empty circle) means the user's role doesn't include this screen.
  LookUp(fxCurrentUserMenuItems, MenuName = fxEnum.MenuNames.Home)
```

### `cmp_SubPageHeader`
Title bar with a back action for detail screens.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Title` | Input | Text | |
| `LeftIcon`, `RightIcon` | Input | Text | `fnOverrideSVGColor(fxSVG.<Name>, fxTheme.Colors.<Token>)` or a built-in icon name |
| `LeftIconOnSelect`, `RightIconOnSelect` | Event | | back action: `If(ctxIsDirty, Select(<Abbr>_btn_NavigateDirty), Select(<Abbr>_btn_Leave))` (`pp-canvas` → `references/screens-and-layout.md`, *Navigation*) |

The library version has no height output: set the instance's `Height` from `fxAppDefaults.Layout.SubPageHeaderHeight`. If `describe_control` shows a height output, bind to that instead.

### `cmp_Tabs`
Tab strip for switching content panels on one screen. Panel visibility tests `SelectedTab`.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `TabsList` | Input | Table | single-column table of labels; order preserved |
| `Default` | Input | Text | |
| `SelectedTab` | Output | Text | |
| `OnChange` | Event | | |

### `cmp_Stepper`
Progress through a multi-step process. In a library project, wizards use `cmp_Stepper`.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `StepsList` | Input | Table | rows of `Label`, `Status` (from `Self.StepStatuses`), optional `EventParameter` |
| `StepStatuses` | Output | Record | `Incomplete`, `Active`, `Completed` |
| `NodeTypeStyles` | Input | Table | per-status styling; theme tokens only |
| `Events` | Event | | parameter `EventParam` = the selected step's `EventParameter` |
| `ComponentHeight` | Output | Number | |

### `cmp_Accordion`
Expandable sections — FAQ screens, long read-only content.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `Items` | Input | Table | rows of `Header` (short plain text) and `Body` (HTML) |
| `MaxBodyHeight` | Input | Number | |

### `cmp_Greetings`
Personalised welcome on the landing screen.

| Property | Kind | Type | Notes |
|---|---|---|---|
| `UpperText`, `LowerText` | Input | Text | e.g. time-of-day greeting, user name |
| `Image` | Input | Text | `""` for none |
| `ImageLayouts` | Output | Record | `Left`, `Right`, `None` — set in `ComponentStyle.Image.Layout` |
| `ComponentHeight` | Output | Number | |

---

Charts and other data visualisation: see the `pp-canvas-visuals` skill.

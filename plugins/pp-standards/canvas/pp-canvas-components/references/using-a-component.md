# Using a component

How a screen uses a component: the overlay and feedback components every screen shares, consuming any component, and deciding whether to build one. How to build one: [building-a-component.md](building-a-component.md).

## Contents

- [Overlay and feedback contracts](#overlay-and-feedback-contracts)
- [Consuming a component](#consuming-a-component)
- [Deciding to build one](#deciding-to-build-one)

---

## Overlay and feedback contracts

### Loading spinner: one per screen, last child, driven by `ctxShowLoading`
It must cover the whole screen and paint above everything; the screen brackets every load and save with `ctxShowLoading` (see `pp-canvas`). The overlay colour is the theme's `SpinnerBG`.

Good:
```yaml
- XX_cmp_LoadingSpinner:
    Control: CanvasComponent
    ComponentName: cmp_LoadingSpinner
    ComponentLibraryUniqueName: "{{PREFIX}}_<componentlibraryname>"
    Properties:
      BackgroundColor: =fxTheme.Colors.SpinnerBG
      SpinnerImage: =fxSpinnerImage
      SpinnerSize: =fxAppDefaults.Layout.SpinnerSize
      Visible: =ctxShowLoading
      Width: =Parent.Width
      Height: =Parent.Height
```

Bad:
```yaml
      BackgroundColor: =RGBA(0,0,0,.1)
      Visible: =true
```

### Alert: inline, page-level messages; `Notify` for transient feedback
An alert stays on the page until dismissed and needs space in the layout, so it sits in an auto-layout container with `Height: =Self.ComponentHeight`. Save results and short confirmations use `Notify` with text from `fxAppDefaults`.

Good:
```powerfx
AlertType: =Self.AlertTypes.Warning
BodyText: =fxAppDefaults.Strings.SubmissionWindowClosing   // a string the app adds to fxAppDefaults.Strings
Height: =Self.ComponentHeight
```

Bad:
```powerfx
AlertType: ="Warning"
BodyText: ="Submission closes soon"
Height: =120
```

### Modal: wrapper container, `ctxShow<Name>Modal`, details record, last child
The modal sits in a full-screen container that is the last child of the screen, visible on `ctxShow<Name>Modal`. The instance inside that wrapper is sized from the wrapper by name (`Width: =XX_con_<Name>Modal.Width`, `Height: =XX_con_<Name>Modal.Height`, and `ModalWidth` from the same width on phone), never `Parent.Width` / `Parent.Height`, which rendered at 500 × 200. Title, buttons and any other content come from `ctx<Name>ModalDetails`, so one modal serves several confirmations. The confirmation modal is `ctxShowConfirmationModal` + `ctxConfirmationModalDetails = {ModalTitle, ModalBody, Buttons: Table({Label, EventParameter, Style, DisplayMode})}`; `EventParameter` is an `fxEnum.ModalActions` member and `Style` comes from the instance's `ButtonTypes` output. Button handling switches on `ButtonParam` (the library modal's `Events`) and ends with `Self.Close()`; `OnClose` resets the context variables. `ModalBody` is shown by a screen text control in the modal's body slot (see [Output layout positions](building-a-component.md#output-layout-positions-when-the-host-places-content-inside-the-component)); the modal paints `fxTheme.Colors.ModalBG` behind itself, so the wrapper container has no fill. Full pattern: `pp-canvas` → `references/screens-and-layout.md` (*Modals*, and *Navigation* for Leave) and `templates/screen-skeleton.pa.yaml`.

Good:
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

Bad:
```powerfx
Title: ="Are you sure?"
Visible: =ctxShowConfirmationModal     // on the component, no full-screen wrapper
Width: =Parent.Width                   // inside the wrapper: 500 x 200, overlay stuck in the top-left corner
```

---

## Consuming a component

### **MUST** Pass `AppTheme: =fxTheme` on every instance — never a pasted copy of the theme record
A pasted record is a second theme: the next colour change misses it and the instance drifts from the rest of the app. Leaving `AppTheme` unset is wrong too: an omitted input is blank, not the component's default (next rule).

Good:
```yaml
- XX_cmp_Submit:
    Control: CanvasComponent
    ComponentName: cmp_Button
    ComponentLibraryUniqueName: "{{PREFIX}}_<componentlibraryname>"
    Properties:
      AppTheme: =fxTheme
      LayoutMinWidth: =0
      LayoutMinHeight: =0
```

Bad:
```yaml
      AppTheme: |-
        ={ Colors: { Primary100: ColorValue("#336699"), … } }
```

### **MUST** Set every input an instance relies on — an omitted input is blank, not its default
An input left out of a `.pa.yaml` instance is written back as an empty formula (`ShowLegend: =`), and `describe_control` lists custom inputs as `Required: true`; Microsoft's skill says required properties must be provided (`references/ControlGuide.md`, "Interpret property defaults and requirements"). Blank Booleans are false and blank numbers are 0, so legends, icons and options silently disappear. The component's default applies only on its own canvas. Set every input whose value matters on the instance, including ones whose default you want. The one exception is `ComponentStyle` on a component that reads every field with `Coalesce`: leave it unset when you override nothing. Never pass `={}` or `=Blank()` to it; both crash `compile_canvas` with an error that names no control (`theme.md`).

Good:
```yaml
- AD_cmp_StatusDonut:
    Control: CanvasComponent
    ComponentName: cmp_PieChart
    Properties:
      AppTheme: =fxTheme
      LayoutMinWidth: =0
      LayoutMinHeight: =0
      ShowLegend: =true
      ShowLabels: =true
      Animate: =true
      AnimationDuration: =0.6
```

Bad:
```yaml
- AD_cmp_StatusDonut:
    Control: CanvasComponent
    ComponentName: cmp_PieChart
    Properties:
      AppTheme: =fxTheme      # ShowLegend left out "because the default is true": no legend
```

After the first push, sync and search the instance YAML for `: =` with nothing after it; decide for each hit whether blank is safe.

### A component instance in an auto-layout container sets `LayoutMinWidth: =0` and `LayoutMinHeight: =0`
Why: a component instance's default minimum is 640 × 640, so in an auto-layout container it never shrinks below that and overflows on phone.

Good:
```yaml
      LayoutMinWidth: =0
      LayoutMinHeight: =0
```

Bad: both left out, so the instance keeps its 640 × 640 minimum.

### Set enum inputs from the instance's own enum output
Self-referencing the enum keeps the value valid when the component changes, and reads clearly.

Good:
```powerfx
ButtonType: =Self.ButtonTypes.PrimaryFilled
IconPlacement: =Self.IconPlacementTypes.Left
```

Live-check: two instances on one screen setting an input from their own enum output (Microsoft Learn lists a circular-reference warning for input-from-output bindings across instances); switch to `fxEnum` members if Studio warns.

Bad:
```powerfx
ButtonType: ="Primary (Filled)"
```

### Override styling through `ComponentStyle` with theme tokens only
Override per instance, not by adding properties or forking. Every value in the override is a `Self.AppTheme` token. Components built to this contract accept a partial record (they `Coalesce` every field). Older library components may not; for those, start from the component's default record and change only the values you need.

Good:
```powerfx
// component built to this contract
ComponentStyle: ={ Fill: Self.AppTheme.Colors.Primary100 }
// older library component
ComponentStyle: ={
    TextFont: Self.AppTheme.Typography.FontFamily,
    Fill: Self.AppTheme.Colors.Primary100,
    /* …rest of the default record, unchanged… */
}
```

Bad:
```powerfx
ComponentStyle: ={ Fill: RGBA(51, 93, 190, 1) }
```

### Import from the library; copy only with a stated reason
An imported component receives library updates; a copied one never does. Copy only for a deliberate one-off, and say why in a comment on the copied component.

Good:
```yaml
- XX_cmp_Search:
    Control: CanvasComponent
    ComponentName: cmp_SearchBar
    ComponentLibraryUniqueName: "{{PREFIX}}_<componentlibraryname>"
```

Bad:
```yaml
# local copy of cmp_SearchBar, edited in place, no comment
ComponentDefinitions:
  cmp_SearchBar2:
```

---

## Deciding to build one

### Make it a component when it repeats three times on one screen, or twice across screens
Below that, a component costs more (inputs, theme default, maintenance) than it saves. Above it, copies drift apart.

Build one when:
- the pattern repeats as above, **and**
- it has a clear input/output boundary, **and**
- it adds behaviour or layout logic, not just one styled control.

Do not build one when:
- it is one native control with styling only — style the control with `fxTheme` tokens instead;
- it needs a long list of app state to work — that is screen logic;
- it must repeat inside a gallery or form row — components can't be placed there ([Known limitations](https://learn.microsoft.com/power-apps/maker/canvas-apps/create-component#known-limitations)); style the gallery template with `fxTheme` tokens instead;
- the library already has it — check [library-catalog.md](library-catalog.md) first; extend the library component instead of building a near-duplicate.

Good:
```text
A file card (icon, name, size, open action) appears on the detail panels of two screens → cmp_FileCard.
```

Bad:
```text
A blue label used on two screens → cmp_BlueLabel.
```

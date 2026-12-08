# Building a component

How our team builds a canvas component. Every new component meets this contract before it goes in the component library. Placing a component on a screen, the screen-level overlays and deciding whether to build one: [using-a-component.md](using-a-component.md).

Some library components predate this contract (e.g. `Events`/`ButtonParam`, `LeftIconOnSelect`, Datepicker `SelectedDate` as Text, `cmp_LoadingSpinner` without `AppTheme`). Use them as written; new components follow the contract.

## Contents

- [Components stay sealed](#components-stay-sealed)
- [Naming](#naming)
- [Standard inputs: AppTheme and ComponentStyle](#standard-inputs-apptheme-and-componentstyle)
- [Outputs](#outputs)
- [Events and actions](#events-and-actions)
- [Reset behaviour](#reset-behaviour)
- [Responsive input](#responsive-input)
- [Validation contract](#validation-contract)

---

## Components stay sealed

### **MUST** Everything a component needs comes in through its inputs; "Access app scope" stays off
Theme (`AppTheme`), styling (`ComponentStyle`), layout (`IsMobileLayout`), icons (already recoloured) and data are all parameters. The component never reaches into the app's variables, collections, tables, named formulas or functions — so inside a component use `Self.AppTheme…`, not `fxTheme…`, and convert colours inline instead of calling `fnColorToHex`. Text comes in through Text inputs too. Fixed UI text (titles, button labels, accessible labels) comes from `fxAppDefaults.Strings`: the input's default is an English placeholder for the library editor, and every instance passes the string. Data text (a status's display name, a record title) comes from the data.

Why: the same component then works on any screen, in any app, and can move into the component library without rework. What a component can and cannot reach is Microsoft's platform behaviour — see [Canvas component overview: Scope](https://learn.microsoft.com/power-apps/maker/canvas-apps/create-component#scope) (library components can never use app scope).

Good:
```yaml
XX_cmp_StatusCard:
  AppTheme: =fxTheme
  IsMobileLayout: =fxIsMobileLayout
  Icon: =fnOverrideSVGColor(fxSVG.Check, fxTheme.Colors.Success100)   # add Check to fxSVG if the app lacks it
  Items: =colRequestsByStatus
```

Bad: a component with Access app scope on that reads `colRequests` or `gblSelectedRequest` directly.

---

## Naming

### Name components `cmp_PascalCase`
One prefix makes every component findable in the tree view and in formulas, and separates it from screens (`scr_`) and screen controls.

Good:
```yaml
ComponentDefinitions:
  cmp_FileCard:
```

Bad:
```yaml
ComponentDefinitions:
  FileCardComponent:
  cmpFileCard:
```

### Name controls inside a component `<type>_<ComponentStem><Part>`, with no screen abbreviation
Studio does not namespace controls inside a component: every control name must be unique across the whole app, so `lbl_Title` in two components fails to compile ("An entity with name … already exists"). The component's name without `cmp_` (its stem) keeps the names unique. A screen abbreviation inside a component is wrong on every screen that hosts it. Use the same type prefixes as screen controls (see `pp-canvas`).

Good:
```yaml
cmp_Button:
  Children:
    - conh_ButtonTextAndIcon:
        Children:
          - ico_ButtonIconLeft:
          - lbl_ButtonText:
cmp_DataTile:
  Children:
    - conh_DataTileRow:
        Children:
          - lbl_DataTileHeader:
```

Bad:
```yaml
cmp_DataTile:
  Children:
    - conh_Row:            # clashes with conh_Row in any other component
    - HS_lbl_Header:       # screen abbreviation inside a component
    - Label1:
```

### Name custom properties PascalCase, by role
Consumers read property names in the formula bar; a consistent shape lets them guess correctly.

| Kind | Pattern | Examples |
|---|---|---|
| Data input / output | PascalCase noun | `Label`, `HintText`, `SelectedDate`, `SearchText` |
| Boolean | `Is*`, `Allow*`, `Enable*`; `Show*` only for an input that shows or hides one part | `IsMandatory`, `AllowEmptySelection`, `EnableCloseIcon`, `ShowLegend` |
| Event | `On<Event>` | `OnSelect`, `OnChange`, `OnClose`, `OnLeftIconSelect` |
| Action | verb | `Close`, `Clear`, `Focus` |
| Enum output | plural noun | `ButtonTypes`, `AlertTypes`, `StepStatuses` |
| Internal computed table | `<Name>_Internal` | `Buttons_Internal`, `Tabs_Internal` |

Good:
```yaml
OnLeftIconSelect:
  PropertyKind: Event
IsMandatory:
  PropertyKind: Input
  DataType: Boolean
```

Bad:
```yaml
LeftIconOnSelect:      # event name must start with On
  PropertyKind: Event
Mandatory:             # boolean without Is/Allow/Enable
  PropertyKind: Input
  DataType: Boolean
```

### Prefix variables inside a component `var`
Inside a component, variables are created with `Set` (components don't support `UpdateContext` — see [Known limitations](https://learn.microsoft.com/power-apps/maker/canvas-apps/create-component#known-limitations)); they are scoped to the component instance, so they are prefixed `var` (e.g. `varIsDismissed`). `gbl` and `ctx` are for screens and the app; using them inside a component suggests state the host can see.

Good:
```powerfx
OnReset: =Set(varIsDismissed, Self.DefaultDismissValue)
```

Bad:
```powerfx
OnReset: =Set(gblIsDismissed, Self.DefaultDismissValue)
```

### Give every component and every custom property a real Description
The description is the only documentation a consumer sees in Studio (the tooltip on the property). "A custom property" means nobody wrote one. State units and what blank or `0` means, so nobody has to open the component.

Good:
```yaml
FileSize:
  PropertyKind: Input
  DisplayName: File Size
  Description: File size in bytes. Leave 0 or blank to hide the size.
  DataType: Number
```

Bad:
```yaml
FileSize:
  PropertyKind: Input
  Description: A custom property
  DataType: Number
```

Studio also writes a `DisplayName`; the pa.yaml schema marks it deprecated, so keep it when it is there but don't rely on it.

The component itself gets a one-sentence `Description` saying what it is for.

### Set `AllowCustomization` per requirement, on library components only
It decides whether a consuming app may edit the component, which makes a local copy that no longer receives library updates ([Microsoft Learn: library component customization](https://learn.microsoft.com/power-apps/maker/canvas-apps/component-library#library-component-customization)). It takes effect only in a component library; an app component ignores it and compiling warns, so the app-component template leaves it out.

- `false` for a component every app must keep in step with the library: buttons, inputs, headers, modals.
- `true` only when the requirement is that apps adapt the component locally (a starting point, not a shared standard), and say so in the component's `Description`.

### Type each property by what it carries
A date sent out as text forces every consumer to parse it back and breaks on locale. Dates are `DateAndTime`, numbers `Number`, images `Image`, colours `Color`.

Good:
```yaml
SelectedDate:
  PropertyKind: Output
  DataType: DateAndTime
```

Bad:
```yaml
SelectedDate:
  PropertyKind: Output
  DataType: Text
```

### Give a `Table` input a literal default; apply theme values inside the component
The default is the table's only schema. A `Table` default that reads `Self.AppTheme` gets a sample type (`SampleBooleanField`, `SampleNumberField`, `SampleStringField`), and any host that passes a real table then fails ("The table passed in has none of the expected columns"). Write literal rows with every column, and fall back to theme tokens where the component draws. A `Record` default that reads `Self.AppTheme` (`ComponentStyle`) is fine.

Good:
```yaml
SeriesConfig:
  DataType: Table
  Default: |-
    =Table({Series: "Series 1", Color: ""}, {Series: "Series 2", Color: ""})
```
A blank `Color` is replaced by the theme palette inside the drawing formula.

Bad:
```yaml
SeriesConfig:
  DataType: Table
  Default: |-
    =Table({Series: "Series 1", Color: Mid(JSON(Self.AppTheme.Colors.Teal100), 2, 7)})
```

---

## Standard inputs: AppTheme and ComponentStyle

### **MUST** Every component has an `AppTheme` input (Record) whose default is a theme record with all five groups and every token the component reads
Components stay sealed (see above), so the theme is passed in. The default is a theme record with all five groups and every token the component reads (a library component: every token the library reads), so the component renders correctly in the library editor, where no app theme exists. Keep the first-line comment telling the consumer what to pass.

Good:
```yaml
AppTheme:
  PropertyKind: Input
  DisplayName: App Theme
  Description: Theme object of the app. Pass fxTheme.
  DataType: Record
  Default: |-
    =//Replace with fxTheme (defined in App.Formulas)
    // The project's fxTheme at Phone scale: all five groups and every token the component reads (a library component:
    // every token the library reads); values here are placeholders.
    {
        Colors: { /* … the project's colour tokens, as in fxTheme … */ },
        Typography: { FontFamily: Font.'Segoe UI', Size: { /* … */ } },
        BorderRadius: { S: 4, M: 8, L: 16, XL: 24, Button: 8, Component: 8, Card: 16 },
        Spacing: { '2XS': 2, XS: 4, S: 8, M: 12, L: 16, XL: 20, '2XL': 24, '3XL': 32 },
        Other: { PxToPtConversionFactor: 0.75, BorderWidth: 2 }
    }
```

Bad:
```yaml
AppTheme:
  PropertyKind: Input
  DataType: Record
  Default: ={}        # renders blank in the library editor
```

A component cannot read `fxDesignScale`, so the numbers in its default `AppTheme` are literals: Phone-layout values (Tablet-layout base × 2), the scale our libraries are built at. They only make the component render in the library editor; apps always pass `fxTheme`, which applies `fxDesignScale`.

This default is the one place the theme is legitimately duplicated. When a token is added to the standard theme, add it to the library components' defaults too; a project-only token goes only into the defaults of the project's own components.

### **MUST** Every component has a `ComponentStyle` input (Record) whose defaults derive from `Self.AppTheme`
`ComponentStyle` lets a consumer restyle one instance without forking the component or adding ten inputs. Deriving every default from `Self.AppTheme` means a theme change restyles every instance.

Good:
```yaml
ComponentStyle:
  PropertyKind: Input
  DisplayName: Component Style
  Description: Object holding custom values for component styling
  DataType: Record
  Default: |-
    ={
        TextFont: Self.AppTheme.Typography.FontFamily,
        TextFontSize: Self.AppTheme.Typography.Size.BodyMD,
        Fill: Self.AppTheme.Colors.Neutral00,
        BorderRadius: Self.AppTheme.BorderRadius.Card,
        Padding: { Top: Self.AppTheme.Spacing.L, Left: Self.AppTheme.Spacing.L,
                   Bottom: Self.AppTheme.Spacing.L, Right: Self.AppTheme.Spacing.L }
    }
```

Bad:
```yaml
Default: |-
  ={ Fill: RGBA(255,255,255,1), Padding: 16 }
```

### Read `ComponentStyle` with a theme-token fallback
Consumers pass partial records; a missing field would otherwise render as blank. The fallback is always a theme token, never a literal. A Coalesce fallback is the same expression as that field's default, so an instance that leaves `ComponentStyle` unset looks like the default (`If(cmp_<Name>.IsMobileLayout, …)` when the default reads `Self.IsMobileLayout`).

Good:
```powerfx
Fill: =Coalesce(cmp_FileCard.ComponentStyle.Fill, cmp_FileCard.AppTheme.Colors.Neutral00)
```

Bad:
```powerfx
Fill: =Coalesce(cmp_FileCard.ComponentStyle.Fill, RGBA(255, 255, 255, 1))
```

### Group style values by part and state
Nested records (`TextColor.Normal / Pressed / Disabled`, `Padding.Top / Left / Bottom / Right`, `Header.Title.FontSize`) keep a large style record readable and let a consumer find the value to change.

Good:
```powerfx
TextColor: { Normal: Self.AppTheme.Colors.Neutral00,
             Pressed: Self.AppTheme.Colors.Primary100,
             Disabled: Self.AppTheme.Colors.Neutral60 }
```

Bad:
```powerfx
TextColorNormal: Self.AppTheme.Colors.Neutral00,
TextColorPressed: Self.AppTheme.Colors.Primary100,
```

### Derive fixed sizes inside a component from `Self.AppTheme` tokens, never literals
An icon size or button width written as a number fits one layout only. The host passes `fxTheme`, whose tokens already carry `fxDesignScale`, so a size derived from a token follows the app's layout; a literal `32` is twice the standard icon in a Tablet-layout app.

Good:
```powerfx
Icon:    { Size: Self.AppTheme.Spacing.'3XL' },     // the default icon size (the design may set another token)
Button:  { Width: Self.AppTheme.Spacing.'3XL' * 5 },
TapArea: Self.AppTheme.Spacing.'3XL' * 2.75          // 44 x fxDesignScale
```

`* 2.75` gives 44 only when the design's `'3XL'` is 16; if it is not, use `<that step> * 44 / 16`.

Bad:
```powerfx
Icon:   { Size: 32 },
Button: { Width: 160 }
```

---

## Outputs

### Output `ComponentHeight` whenever the height depends on content
An auto-layout parent needs the component's real height when text wraps, a message appears or a panel collapses. Set the component's own `Height` from it.

Good:
```yaml
ComponentHeight: =conv_FileCardContent.Height
Height: =Self.ComponentHeight
```

Bad:
```yaml
Height: =240      # error message gets clipped
```

The consumer then sets `Height: =Self.ComponentHeight` on the instance. A component whose width depends on its content (a badge that hugs its text) outputs `ComponentWidth` the same way; the instance sets `Width: =Self.ComponentWidth`.

In a horizontal container whose height feeds `ComponentHeight`, children use `AlignInContainer.Start` or `Center`, never `Stretch`. In a vertical container the cross axis is the width, so `Stretch` is fine (`pp-canvas` → `references/screens-and-layout.md`, *Containers, not coordinates*).

### A card component with a shadow or a border insets the card inside its own bounds
The component's bounds clip what is drawn outside them, so a root card at `X: 0`, `Y: 0`, `Width: =Parent.Width` loses its shadow (and its border's outer pixel) on every side the bounds touch. When the card has a `DropShadow` other than `None`, or a visible border, leave room for it on all four sides, from a spacing token, and count it in `ComponentHeight`. The host then lines the instance up by its bounds as usual (`pp-canvas` → `references/screens-and-layout.md`, *A card with a shadow or a border keeps room for it on every side*).

Good:
```yaml
ComponentHeight: =conv_PersonCardContent.Height + 2 * Self.AppTheme.Spacing.S
- conv_PersonCardContent:
    Properties:
      DropShadow: =DropShadow.Regular
      X: =cmp_PersonCard.AppTheme.Spacing.S
      Y: =cmp_PersonCard.AppTheme.Spacing.S
      Width: =Parent.Width - 2 * cmp_PersonCard.AppTheme.Spacing.S
```

Bad:
```yaml
ComponentHeight: =conv_PersonCardContent.Height
- conv_PersonCardContent:
    Properties:
      DropShadow: =DropShadow.Regular   # cut off on every side the component's bounds touch
      X: =0
      Y: =0
      Width: =Parent.Width
```

### Compute `ComponentHeight` and "has data" outputs from the input, never from a gallery
Microsoft's skill forbids driving a height or an empty state from a gallery's `AllItems` / `AllItemsCount` (`references/CreateGalleryLayout.md`, `QACHK-HIDDEN-BOUNDED-LIST`; `references/LayoutGuide.md`). Inside a component, count the input table: `CountRows(Self.Items)` or `CountRows(Filter(Self.Items, …))`.

Good:
```powerfx
HasRows: =!IsEmpty(Filter(Self.Items, ParentId = Self.SelectedParentId))
```

Bad:
```powerfx
HasRows: =galv_ItemListRows.AllItemsCount > 0     // the gallery that HasRows hides
```

### Expose every fixed set of input values as a plural enum output
A typo in a typed string silently falls through to a default; a typo in `Self.ButtonTypes.Primry` is a formula error. Name the output after the input in plural (`ButtonType` → `ButtonTypes`) and default the input from it.

Good:
```yaml
AlertTypes: |-
  ={ Information: "Information", Success: "Success", Warning: "Warning", Error: "Error" }
# input
AlertType:
  Default: =Self.AlertTypes.Information
```

Bad:
```yaml
AlertType:
  Description: Information, Success, Warning or Error
  Default: ="Information"
```

### Name internal computed tables `<Name>_Internal`
A component sometimes needs an output that numbers or enriches an input table (order, GUID, computed style). The suffix tells consumers not to bind to it.

Good:
```powerfx
Buttons_Internal: =ForAll(Sequence(CountRows(Self.Buttons)), /* add order, style */)
```

Bad:
```powerfx
ButtonsTable: =ForAll(Sequence(CountRows(Self.Buttons)), /* … */)
```

Keep `*_Internal` tables narrow:
- build one only from the component's inputs;
- read it only inside the same component: `Self.<Name>_Internal` in the component's own properties, `cmp_<Name>.<Name>_Internal` in its child controls (a gallery's `Items`);
- never reference one output from another output's formula by component name (`cmp_ItemList.Items_Internal` in another output): that broke the compile of every instance in the app, with misleading errors.

An output `Table` has no declared schema. When you write the component as YAML, compile before relying on an `*_Internal` table; if it does not compile cleanly, compute the table where it is used (the gallery's `Items`) instead.

### Output layout positions when the host places content inside the component
A modal body or form-field slot is filled by screen controls positioned over the component. Output `<Part>X`, `<Part>Y` and `<Part>Width` so the host never hard-codes offsets.

Good:
```powerfx
// screen control inside the modal body
X: =XX_cmp_ConfirmationModal.BodyContentX
Width: =XX_cmp_ConfirmationModal.BodyContentWidth
```

Bad:
```powerfx
X: =412
```

---

## Events and actions

### Raise an `On<Event>` event; let the host decide what happens
The component does not know the app's data, screens or error log. It raises an event and the host writes the behaviour. Give each event a commented example default, not live behaviour that would fire in every consuming app.

Good:
```yaml
OnClose:
  PropertyKind: Event
  DisplayName: On Close
  Description: Triggered when the modal is closed
  ReturnType: None
  Default: |-
    =//e.g. UpdateContext({ctxShowConfirmationModal: false})
```

Bad:
```yaml
OnClose:
  PropertyKind: Event
  Default: =Patch({{APP}}_Requests, ThisRecord, {Status: "Closed"})
```

### A component never runs `Download` or `Launch` itself; it raises an event and the screen acts
Opening a file or a link is the host's decision: which URL, whether the user must sign in first, what happens after. Raise an event such as `OnDownloadSelect` and let the screen run the action.

Good:
```yaml
# component
OnDownloadSelect:
  PropertyKind: Event
  Description: Raised when the download icon is selected. The host opens the file.
  ReturnType: None
  Default: |-
    =//e.g. Download(Self.FileUrl)
```
```powerfx
// host
OnDownloadSelect: =Download(Self.FileUrl)
```

Bad:
```powerfx
// inside the component
img_AttachmentDownload.OnSelect: =Download(cmp_Attachment.FileUrl)
```

### Pass a parameter when one event serves many items
A modal with N buttons or a stepper with N steps raises one event with a Text parameter identifying the item. Each item in the input table carries an `EventParameter`; the host switches on it using `fxEnum` values.

Good:
```yaml
# component
OnButtonSelect:
  PropertyKind: Event
  ReturnType: None
  Parameters:
    - EventParameter:
        Description: EventParameter of the selected button
        DataType: Text
```
```yaml
# host
OnButtonSelect: |-
  =Switch(EventParameter,
      fxEnum.ModalActions.Confirm,
          UpdateContext({ctxShowLoading: true});
          If(fnSave<Thing>(ctx<Thing>), UpdateContext({ctxIsDirty: false}); Select(XX_btn_RefreshData));
          UpdateContext({ctxShowLoading: false}),
      fxEnum.ModalActions.Leave, Select(XX_btn_Leave),
      fxEnum.ModalActions.Cancel, false
  ); Self.Close()
```

The library `cmp_Modal` predates this contract: it raises `Events` with the parameter `ButtonParam`. Consume it as written — `Events: =Switch(ButtonParam, fxEnum.ModalActions.Confirm, …, fxEnum.ModalActions.Cancel, false); Self.Close()`. New components use `On<Event>` with a parameter.

Bad:
```yaml
OnButton1Select:
OnButton2Select:
OnButton3Select:
```

### Use action properties for what the host triggers
When the host needs to make the component do something (close, clear, focus), expose an action rather than a toggle input the host has to flip and reset.

Good:
```powerfx
// component
Clear: =Set(varSearchText, Blank()); Reset(txt_SearchBarText)
Focus: =SetFocus(txt_SearchBarText)
// host
OnSelect: =XX_cmp_Search.Clear()
```

Bad:
```powerfx
// host
OnSelect: =UpdateContext({ctxClearSearch: true}); UpdateContext({ctxClearSearch: false})
```

---

## Reset behaviour

### Mark inputs that seed internal state `RaiseOnReset`, and re-seed in `OnReset`
When a host changes `Items`, `Default` or `AlertType`, internal variables must follow; otherwise the component shows stale state. `OnReset` re-initialises internal variables and child controls from the inputs, and also runs when the host calls `Reset()` on the instance.

Good:
```yaml
DefaultDismissValue:
  PropertyKind: Input
  DataType: Boolean
  RaiseOnReset: true
```
```powerfx
OnReset: =Set(varIsDismissed, Self.DefaultDismissValue)
```

Bad:
```powerfx
// no OnReset: the alert stays dismissed after the host shows a new message
```

---

## Responsive input

### Pass layout state in as an input; never read app formulas from inside a component
Components stay sealed, so they do not read `fxIsMobileLayout`. Add an input and let the host pass the formula, so the component follows the app's breakpoints instead of guessing from its own width.

Good:
```yaml
# component
IsMobileLayout:
  PropertyKind: Input
  DisplayName: Is Mobile Layout
  Description: True when the app is in mobile layout. Pass fxIsMobileLayout.
  DataType: Boolean
  Default: =false
```
```powerfx
// host
IsMobileLayout: =fxIsMobileLayout
```

Bad:
```powerfx
// inside the component
LayoutDirection: =If(App.Width < 1080, LayoutDirection.Vertical, LayoutDirection.Horizontal)
```

---

## Validation contract

### Input components display `IsMandatory` and `ErrorMessage`; the screen decides the message
The screen owns the validation rules (it runs `fnValidate*` and holds `ctxValidationErrors`). The component only shows the mandatory marker and whatever message it is given. Keeping rules on the screen means one place to change them and one place `Patch` checks before saving.

Good:
```powerfx
// host
IsMandatory: =true
ErrorMessage: =LookUp(ctxValidationErrors, Key = fxEnum.<Thing>Fields.<Field> && IsError).ErrorMessage
```

Bad:
```powerfx
// inside the component
lbl_TextInputError.Text: =If(IsBlank(txt_TextInputValue.Text), "Name is required")
```

### **MUST** Components never save data, call flows or log errors
A component that patches a table or writes to the error log hides data access from the screen, duplicates the error-handling pattern and breaks in any app with a different schema. Raise an event; the screen saves and logs (see `pp-canvas` error handling).

Good:
```powerfx
// host
OnChange: =UpdateContext({ctxSelectedDate: XX_cmp_DueDate.SelectedDate})
```

Bad:
```powerfx
// inside the component
OnChange: =Patch({{APP}}_Requests, LookUp(...), {DueDate: dtp_DatepickerDate.SelectedDate})
```

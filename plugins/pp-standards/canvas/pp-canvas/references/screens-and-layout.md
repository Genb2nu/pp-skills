# Screens and layout

## Contents
- The standard screen set
- Persona switching for testing
- The splash screen bootstrap
- Containers, not coordinates (room for shadows and borders)
- Modals
- Loading state
- Navigation (unsaved work, tappable gallery rows)

---

## The standard screen set

### **MUST** Every app has `scr_Splash` and a landing screen; the others come with their pattern

| Screen | Kind | Included | Purpose |
|---|---|---|---|
| `scr_Splash` | baseline | every app | start screen: runs start-up (loads roles with Security roles), decides where the user goes |
| `scr_Home` | baseline | every app (the landing screen; the design may name it otherwise) | landing screen after the splash |
| `scr_NonAuthorized` | pattern: Security roles | when `AGENTS.md` → *Design* → Security roles is yes | the user has no role for this app |
| `scr_Maintenance` | pattern: Maintenance | when *Design* → Maintenance screen is yes | the app is switched off by a config flag |
| `scr_FAQ` | pattern | only when asked or in the design | questions and answers from configuration. Without it, delete its row from `fxMenuItems` |
| `scr_<Thing>`, `scr_<Thing>Details`, `scr_New<Thing>`, `scr_<Name>Dashboard` | design | as the design needs | feature screens |

Why: an app secured by roles needs somewhere to send users who have no access; without it they land on a half-working home screen. A project with a maintenance mode also needs somewhere to send users during maintenance. An app with neither has nowhere else to send anyone, so it builds neither screen.

Bad: `scr_NonAuthorized` in an app with no security roles; `scr_Maintenance` in a project without maintenance.

What these screens look like (layout, image, typography) comes from the project's design. Their behaviour is the standard.

### **MUST** `scr_NonAuthorized` reads no data source
Pattern: Security roles.

The user has no access, so any data call fails or shows an error. The screen shows:
- a title and a message hard-coded in the app: `fxAppDefaults.Strings` (`ScreenTitles.NonAuthorized` / `NonAuthorizedMessage`), never a config table or any other table;
- an image from Media (in `fxAppDefaults.App`), per the design;
- no navigation to screens the user cannot use.

Starter: [../templates/scr_NonAuthorized.pa.yaml](../templates/scr_NonAuthorized.pa.yaml).

Bad: the no-access message read from `fxConfig`; a gallery or `LookUp` on the screen; the app's navigation menu on it.

`scr_Maintenance`, when the project has it, shows a title and a message from `fxAppDefaults.Strings` (`ScreenTitles.Maintenance` / `MaintenanceMessage`), loads no data and offers no navigation to screens the user cannot use.

---

## Persona switching for testing

### **MUST** A persona switch is shown only in test environments, changes only the app's role flags, and is logged
Pattern: built only when the requirements or the user ask for it, and only in an app with Security roles. It brings the config column Environment is UAT.

Testers may switch the app to another role's view (a control placed where the design puts test tools, by default a button on the landing screen, opening a modal that sets which roles the app acts as) only when:
- the control is visible only when a config flag is on, e.g. `Visible: =fxConfig.'Environment is UAT'`, and that flag is off in production;
- it changes only the app's own role flags (`fxIsUser<Role>`); it never grants Dataverse roles or privileges, so the server still enforces the tester's real access;
- it does that by rewriting `colUserRoles` with the chosen roles' names (`ClearCollect(colUserRoles, …)`, the one place besides the splash that writes it), so the role flags, which are named formulas over it, follow; it never calls the roles flow or Dataverse. Retry on the splash, or reopening the app, restores the real roles;
- every switch is logged to the error log table with `fnPatchError` (`scpFunction: "Switch persona"`, the chosen roles in `scpAdditionalDetails`), so test results can be traced to the persona used.

Why: testers need to see each role's screens without a test account per role, but a switch that reaches production or changes real privileges is a security hole.

Bad: a persona switch always visible; one hidden only by a comment; one that calls a flow to add the tester to a security role.

---

## The splash screen bootstrap

### The splash screen runs start-up from a hidden `SS_btn_Initialize` button
Every app has it; what it does depends on the patterns:

| Patterns on | `SS_btn_Initialize` does |
|---|---|
| neither | `Navigate(scr_Home)` |
| Maintenance only | maintenance → `scr_Maintenance` for everyone; otherwise home |
| Security roles only | load roles; then home (has a role) → non-authorized |
| both | load roles; then maintenance (except admins) → home (has a role) → non-authorized |

The outline and formula below are the full case (both patterns); leave out the parts of a pattern the project doesn't have.

Outline only — the valid `.pa.yaml` is [../templates/scr_Splash.pa.yaml](../templates/scr_Splash.pa.yaml):
```text
scr_Splash                         OnVisible: Select(SS_btn_Initialize)
├── SS_conv_HiddenControls         Visible: false
│   └── SS_btn_Initialize          OnSelect: the formula below
└── SS_conv_SplashContent          content per the design (default: logo, app name, themed SVG spinner)
    ├── SS_lbl_RolesLoadFailed     Visible: ctxRolesLoadFailed
    └── SS_cmp_RetryButton         Visible: ctxRolesLoadFailed; OnSelect: Select(SS_btn_Initialize)
```

`SS_btn_Initialize.OnSelect`:
```powerfx
UpdateContext({ctxRolesLoadFailed: false});
IfError(
    With(
        {tmpRolesResponse: {{ORG}}_Util_GetSecurityRolesforUser.Run(Text(fxUser.User))},
        If(
            IsBlank(tmpRolesResponse.error_message),
            ClearCollect(colUserRoles,
                ForAll(ParseJSON(tmpRolesResponse.user_roles) As tmpRole,
                    {Name: Text(tmpRole.name), Role: GUID(tmpRole.roleid)})),
            If(!fnPatchError(tmpRolesResponse.error_message, "Get security roles", JSON(tmpRolesResponse), Blank()),
                Notify(fxAppDefaults.Strings.ErrorLogFailed, NotificationType.Error, fxAppDefaults.NotificationTimeOut));
            UpdateContext({ctxRolesLoadFailed: true})
        )
    ),
    If(!fnPatchError(FirstError.Message, "Get security roles", JSON(FirstError), Text(FirstError.Kind)),
        Notify(fxAppDefaults.Strings.ErrorLogFailed, NotificationType.Error, fxAppDefaults.NotificationTimeOut));
    UpdateContext({ctxRolesLoadFailed: true})
);
If(
    !ctxRolesLoadFailed,
    If(
        // only when the project has scr_Maintenance; otherwise leave this line out
        fxConfig.'Maintenance Mode' && !fxIsUserAdmin, Navigate(scr_Maintenance, ScreenTransition.None),
        fxIsUserAdmin || fxIsUserApprover,             Navigate(scr_Home, ScreenTransition.None),
        Navigate(scr_NonAuthorized, ScreenTransition.None)
    )
)
```

The roles flow is the project's own utility flow (flow standards: `pp-flows`). The splash relies on this contract:

| | Name | Type | Holds |
|---|---|---|---|
| Input | (first argument) | text | the user's `systemuserid`, a GUID sent as text (`Text(fxUser.User)`) |
| Output | `error_message` | text | blank on success; the failure message otherwise |
| Output | `user_roles` | text | JSON array of `{ "name": <role name>, "roleid": <GUID> }`, one per security role the user has |

Pass the user ID as text: `Text(fxUser.User)`. The Power Apps (V2) trigger has no GUID input type (it offers Text, Yes/No, File, Email, Number and Date), so the flow's input is always text. (Checked 2026-12 in the flow designer; the splash called the roles flow this way and set the role flags right 3 of 3.)

Why the hidden button:
- Per Microsoft's canvas-apps skill (`references/PowerFxGuide.md`), never `Navigate` from the start screen's `OnVisible`. `OnVisible` calls `Select`; the `Navigate` lives in the button's `OnSelect`.
- A button can be run again; Retry is `Select(SS_btn_Initialize)`.

### **MUST** A failed roles call never sends the user to `scr_NonAuthorized`
Pattern: Security roles.

If the roles flow returns an `error_message`, or the call itself fails or times out, log it, stay on the splash and show `fxAppDefaults.Strings.RolesLoadFailed` with a Retry button. Route only once the roles have loaded.

Why: without the roles the app cannot know whether the user has access. Sending them to `scr_NonAuthorized` tells someone with access that they have none, and they report the wrong problem.

Bad: navigating on both branches of the roles check, so a timeout lands on `scr_NonAuthorized`.

Rules:
- When the project has maintenance mode and roles, routing checks maintenance before the role check, so admins can still get in while the app is down for everyone else. Without roles there is no admin bypass: maintenance sends everyone to `scr_Maintenance`.
- The user is never left on a spinner: on failure the spinner hides and the message and Retry show.
- Splash content (default: logo and name) reads `fxAppDefaults.App`; what it shows and how it is laid out comes from the design.

---

## Containers, not coordinates

### Lay screens out with auto-layout containers; `X`/`Y` only on full-screen overlays
`X`/`Y` are allowed only on full-screen overlays (a `con_` manual container or the loading spinner) and the controls inside them, placed as the last children of the screen, and on the direct children of a gallery template: exactly one auto-layout row shell and the transparent row button, both at `X: 0`, `Y: 0` and sized to the template (`Parent.TemplateWidth` / `Parent.TemplateHeight`). Every field and action in the row goes inside the shell, with no `X`/`Y` (Microsoft's `references/CreateGalleryLayout.md` `QACHK-GALLERY-TEMPLATE-LAYOUT`: "Use exactly one direct responsive AutoLayout row shell … move fields/actions inside it without absolute X/Y positioning").

Containers: `conv` vertical, `conh` horizontal, `con` manual (overlays only).

The nest inside the root is the project's screen structure (its design). The fixed parts are the hidden controls first, the root, and the overlays last:
```text
scr_Thing
├── <Abbr>_conv_HiddenControls    hidden buttons for the screen's data work, when it has any
├── <Abbr>_conv_Screen            root: fills the screen
│   ├── <header / navigation>     per the design (optional)
│   └── <Abbr>_conv_Content       sections and actions, per the design
├── <Abbr>_con_<Name>Modal        overlay
└── <loading overlay>             overlay, always last
```
- When the design has fixed chrome (a header or navigation that stays), one content container owns the page scroll. An inner region (a bounded gallery) may scroll on its own.
- Overlays (modal `con_` containers, the loading spinner) are screen-level siblings after the root. This differs from Microsoft's single-root rule on purpose (see *Where we differ* in `SKILL.md`); say so in every brief to Microsoft's builders.
- Every container sets `LayoutMinWidth: =0` and `LayoutMinHeight: =0` (`responsive.md`).
- A fixed-size child of an auto-layout container sets `FillPortions: =0`, as Microsoft's `references/LayoutGuide.md` requires; this includes a container child (an icon circle, a badge, a swatch), which otherwise stretches to share the row.
- Starter file: [../templates/screen-skeleton.pa.yaml](../templates/screen-skeleton.pa.yaml).
- If the design caps the content width, the cap is `fxAppDefaults.Layout.MaxContainerWidth`.
- Padding, gap and radius come from `fxTheme.Spacing` / `fxTheme.BorderRadius`, never a literal.
- `FillPortions: 1` on a transparent `shp_Spacer` is the standard spacer.
- An edit form is one input per field inside a card container, validated with `fnValidate<Thing>` and saved with `fnSave<Thing>` (`error-handling.md`), not the `Form` control.

Why: absolute coordinates do not reflow, and every responsive rule depends on containers.

### A card with a shadow or a border keeps room for it on every side
A container (and a component's own bounds) clips whatever its children draw outside it. A drop shadow is drawn outside the card, so a card that touches its parent's edge loses the shadow on that side; a card that fills its parent exactly has no shadow at all. A border at the parent's edge is half cut off and looks faint. Often only the bottom shows (where the parent happens to be taller), and the gap is easy to miss until you zoom in on a phone.

How far a shadow reaches, in the app's own pixels: `DropShadow.Semilight` about 4 to the sides and 6 below; `DropShadow.Regular` about 8 to the sides and 12 below. A room of 8 on every side showed both in full.

So, for every control with a `DropShadow` other than `None`, or a visible border:
- The direct parent has padding on **all four sides**, at least 8 (from `fxTheme.Spacing`: with the standard scale, `Spacing.S` in a Phone-layout app, `Spacing.L` in a Tablet-layout app). For a heavier shadow, measure it. A zero-padding wrapper (a vertical container that only stacks cards) counts, because it is the parent that clips; padding further up doesn't help.
- The card is never placed at `X: =0` / `Y: =0` with `Width: =Parent.Width` in a parent with no padding.
- Inside a component whose root container is the card, inset the card in the component: `X` and `Y` are the room, `Width: =Parent.Width - 2 * <room>`, and the component's height adds `2 * <room>` (`pp-canvas-components` → `references/building-a-component.md`).
- Check it: open the screen at Phone size and zoom in on each card's corners. The shadow (or border) shows on all four sides.

Good:
```yaml
- RD_conv_Details:                     # only stacks cards, but still pads every side for their shadow
    Properties:
      PaddingTop: =fxTheme.Spacing.S
      PaddingBottom: =fxTheme.Spacing.S
      PaddingLeft: =fxTheme.Spacing.S
      PaddingRight: =fxTheme.Spacing.S
    Children:
      - RD_conv_PersonCard:
          Properties:
            DropShadow: =DropShadow.Regular
```

Bad:
```yaml
- RD_conv_Details:                     # no padding: the cards' shadows are cut off on the top, left and right
    Children:
      - RD_conv_PersonCard:
          Properties:
            DropShadow: =DropShadow.Regular
            X: =0
            Y: =0
            Width: =Parent.Width
```

The spacing step is the project's (the design's shadow and spacing scale); the rule is that the room exists on every side.

### Navigation that moves with the breakpoint: one component, two instances, toggled by `fxIsMobileLayout`
When the design puts navigation in different places per breakpoint (for example a bottom tab bar on phone and a side rail on tablet), build the navigation once as a component and place two instances, each shown on its own breakpoint:
```text
<Abbr>_conv_Screen               root, vertical
├── <Abbr>_conh_Shell            horizontal, FillPortions: 1
│   ├── <Abbr>_cmp_NavRail       Visible: !fxIsMobileLayout; fixed width (FillPortions: 0)
│   └── <Abbr>_conv_Main         FillPortions: 1: header (per the design), then <Abbr>_conv_Content
└── <Abbr>_cmp_TabBar            Visible: fxIsMobileLayout; fixed height (FillPortions: 0)
```
Both instances get the same inputs (`MenuItems: =fxCurrentUserMenuItems`, this screen's selected item, `IsMobileLayout: =fxIsMobileLayout`) and the same navigate handler (with the unsaved-work guard on screens with inputs, *Navigation*). A hidden instance takes no space in auto-layout.

Why: one component keeps the destinations, icons and selected state in one place; two instances let each sit in its own place in the tree without moving controls at run time.

### A container whose `Height` is computed from its children never stretches them on the cross axis
`Stretch` (`LayoutAlignItems.Stretch` on the container, or `AlignInContainer.Stretch` on a child) makes a child of a horizontal row as tall as the row. If the row's `Height` reads that child, the height feeds itself: the editor grows the row without end and Preview collapses it. Use `Start` or `Center` for those children, and stretch only a child whose height is not in the formula (an accent bar). This narrows Microsoft's "Stretch every child" default (`QAChecks.md` Check 7b; see *Where we differ* in `SKILL.md`).

Good:
```yaml
- conh_DataTileRow:
    Properties:
      Height: =Self.PaddingTop + conv_DataTileText.Height + Self.PaddingBottom
      LayoutDirection: =LayoutDirection.Horizontal
      LayoutAlignItems: =LayoutAlignItems.Center
    Children:
      - shp_DataTileAccent:
          Properties:
            AlignInContainer: =AlignInContainer.Stretch    # its height is not in the row's formula
      - conv_DataTileText:
          Properties:
            AlignInContainer: =AlignInContainer.Center
```

Bad:
```yaml
- conh_DataTileRow:
    Properties:
      Height: =Self.PaddingTop + Max(conv_DataTileText.Height, con_DataTileCircle.Height) + Self.PaddingBottom
      LayoutAlignItems: =LayoutAlignItems.Stretch      # the children take the row's height: circular
```

In a vertical container the cross axis is the width, so `Stretch` there is safe and is still the default.

A computed `Height` counts a conditionally visible child only when it is visible, because a hidden child takes no space: a form card adds each field's error label as `+ If(RD_lbl_TitleError.Visible, RD_lbl_TitleError.Height + Self.LayoutGap, 0)`. Counting it always leaves a gap under every valid field; leaving it out clips the card when the message shows.

Write `AlignInContainer` on every container that sits inside another container, even when you want it to follow the parent:
- `AlignInContainer.SetByContainer` to take the parent's `LayoutAlignItems`;
- otherwise `Start`, `Center` or `Stretch`.

A container child without it stretches across the parent's cross axis, whatever the parent's `LayoutAlignItems` says and whatever its own `Height` is. In a row whose height reads it, that is the feeding loop above. Text controls don't stretch by default, but writing it on them too keeps the intent visible.

Good:
```yaml
- RD_conv_NameField:
    Control: GroupContainer
    Properties:
      AlignInContainer: =AlignInContainer.SetByContainer
      Height: =RD_lbl_NameLabel.Height + Self.LayoutGap + RD_lbl_NameValue.Height
```

Bad:
```yaml
- RD_conv_NameField:
    Control: GroupContainer
    Properties:
      Height: =RD_lbl_NameLabel.Height + Self.LayoutGap + RD_lbl_NameValue.Height    # no AlignInContainer: stretches to the row
```

Don't branch `AlignInContainer` on `fxIsMobileLayout` for a child whose height the container reads (`If(fxIsMobileLayout, AlignInContainer.Stretch, AlignInContainer.Start)`): it looks compliant, but the child still collapses. Use `AlignInContainer.Start` and give the phone case its width through `Width` (`If(fxIsMobileLayout, Parent.Width, …)`).

---

## Modals

### A modal is driven by `ctxShow<Name>Modal` and a `ctx<Name>ModalDetails` record
```powerfx
UpdateContext({
    ctxShowConfirmationModal: true,
    ctxConfirmationModalDetails: {
        ModalTitle: fxAppDefaults.Strings.ConfirmationModalTitles.Submit,
        ModalBody:  fxAppDefaults.Strings.ConfirmationModalBodies.Submit,
        Buttons: Table(
            {Label: fxAppDefaults.Strings.Buttons.Cancel,  EventParameter: fxEnum.ModalActions.Cancel,  Style: XX_cmp_ConfirmationModal.ButtonTypes.Outline, DisplayMode: DisplayMode.Edit},
            {Label: fxAppDefaults.Strings.Buttons.Confirm, EventParameter: fxEnum.ModalActions.Confirm, Style: XX_cmp_ConfirmationModal.ButtonTypes.Filled, DisplayMode: DisplayMode.Edit})
    }
})
```
This example uses the library `cmp_Modal`; a project's own modal declares its own row shape, with `EventParameter` from `fxEnum.ModalActions`. With the library modal the rows use its shape (`Label`, `EventParameter`, `Style`, `DisplayMode`); set `DisplayMode: DisplayMode.Edit` or the button is drawn as disabled. `Style` comes from the modal instance's `ButtonTypes` output, never a typed string. The modal instance takes `Buttons: =ctxConfirmationModalDetails.Buttons`. The library modal raises `Events` with the parameter `ButtonParam` (the selected row's `EventParameter`); the screen matches it against `fxEnum.ModalActions`:

```powerfx
Switch(
    ButtonParam,
    fxEnum.ModalActions.Confirm,
        UpdateContext({ctxShowLoading: true});
        // Only when the save worked: Initialize resets the inputs, dirty flag and validation, then reloads,
        // so a second Save cannot create a duplicate. A failed save keeps the input.
        If(fnSaveThing(ctxThing), Select(XX_btn_Initialize));
        UpdateContext({ctxShowLoading: false}),
    // Unsaved-changes modal (Navigation); Select runs after this formula, so the modal closes first.
    fxEnum.ModalActions.Leave,
        Select(XX_btn_Leave),
    fxEnum.ModalActions.Cancel,
        false
);
Self.Close()
```
`ctxThing` is the record Submit built from the inputs and validated (`error-handling.md`, Validation).

- Confirmations, including the unsaved-changes question, use an in-app themed modal (the library `cmp_Modal` when the project uses the library, otherwise the project's own modal), never `Confirm()`. Whether a submit asks for confirmation at all is per design. `Confirm()` is preview in canvas apps and draws the platform dialog, not our themed buttons ([Confirm function](https://learn.microsoft.com/power-platform/power-fx/reference/function-confirm)).
- One show-variable per modal (`ctxShowConfirmationModal`, `ctxShowCriteriaModal`), never a shared `ctxShowModal` with a type field.
- The screen's `OnHidden` resets every modal flag (`UpdateContext({ctxShowConfirmationModal: false, ctxShowLoading: false})`, as in the skeleton), so a modal left open does not reappear when the user comes back to the screen.
- The overlay fills the screen with `fxTheme.Colors.ModalBG`; the modal width is responsive (`If(fxIsMobileLayout, XX_con_ConfirmationModal.Width, fxAppDefaults.Layout.ModalMaxWidth)`).

### Size the modal instance from its wrapper by name, never from `Parent`
The modal sits in a full-screen `con_` wrapper (a manual container, the screen-level sibling after the root). `Parent.Width` / `Parent.Height` on a component instance inside that wrapper do not return the wrapper's size: the instance rendered at 500 × 200, so the overlay covered a small box and the panel sat in the top-left corner. Name the wrapper instead.

Good:
```yaml
- XX_con_ConfirmationModal:
    Control: GroupContainer
    Variant: ManualLayout
    Properties:
      Visible: =ctxShowConfirmationModal
      X: =0
      Y: =0
      Width: =Parent.Width          # the screen
      Height: =Parent.Height
    Children:
      - XX_cmp_ConfirmationModal:
          Properties:
            ModalWidth: =If(fxIsMobileLayout, XX_con_ConfirmationModal.Width, fxAppDefaults.Layout.ModalMaxWidth)
            X: =0
            Y: =0
            Width: =XX_con_ConfirmationModal.Width
            Height: =XX_con_ConfirmationModal.Height
```

Bad:
```yaml
      - XX_cmp_ConfirmationModal:
          Properties:
            Width: =Parent.Width     # inside the wrapper: 500 x 200, overlay stuck in the top-left corner
            Height: =Parent.Height
```

Check it in Preview: open every modal after scrolling the screen, at Phone and Tablet size; the overlay covers the whole screen and the panel is centred. Close it every way it allows: its buttons, the X and the overlay when those are enabled.

---

## Loading state

### Bracket every load or save with `ctxShowLoading`
```powerfx
UpdateContext({ctxShowLoading: true});
fnSaveApproval(…);
UpdateContext({ctxShowLoading: false})
```
The loading spinner (the library `cmp_LoadingSpinner` or the project's own overlay) sits in an overlay with `Visible: =ctxShowLoading`.

Why: a spinner that never clears on the error path traps the user. Make sure `false` is set on every path.

### Choose a spinner or a skeleton
Two loading states, both driven by `ctxShowLoading`:
- **Spinner** (default): saves, deletes, flow calls, and loads that usually finish within about a second. The overlay covers the screen and blocks input.
- **Skeleton** (option): screen content that takes longer to load, such as a dashboard, a long list or a detail page reloading after a filter change. Gray cards in the shape of the content appear where the tiles, charts, lists and tables will be, with a light band sweeping across. The overlay is solid (the screen background behind the cards), so nothing under it shows, even when the user had scrolled. Every card stays skeleton until the whole load is done, then the content appears together. The controls that start a load (filters, search) are disabled while it runs, so a second load can't start mid-way.

Build the skeleton from [../templates/loading-skeleton.pa.yaml](../templates/loading-skeleton.pa.yaml): **one** `Image` overlay over the content area (not over the header and the filters), `Visible: =ctxShowLoading`, whose SVG reads each real card's `X`, `Y`, `Width` and `Height` and picks a shape per card (`Tile`, `Chart`, `Bars`, `Rows`). It is placed with the other overlays as a screen-level sibling after the root, and it paints the whole area with the screen background before drawing the cards: a formula can't read or reset a container's scroll, so after the user has scrolled, the cards are drawn at their unscrolled positions and the scrolled content would otherwise show through the gaps.

Why: users judge a wait by what they see. On a dashboard that took about 11 seconds, the skeleton showed the page's outline in 0.3 seconds instead of a spinner over old numbers. Drawn from the real cards, it stays in place at every width; a dozen placeholder rectangles with their own positions drift away from the cards they stand for.

Bad: a skeleton that leaves some numbers showing early while others are still loading, unless the design asks for it; a skeleton over the filters, which hides what the user just changed.

---

## Navigation

### Navigate explicitly and pass context in the call
- `Navigate(scr_Target, ScreenTransition.None)`.
- Pass screen context with the third argument: `Navigate(scr_RequestDetails, ScreenTransition.None, {ctxSelectedRequest: ThisItem})`. Use a `gbl` only when several screens need the value.
- `Back()` only where the user can arrive from exactly one place.

### Guard unsaved work with `ctxIsDirty`, `ctxLeaveTarget` and two hidden buttons
- Every input that edits the record sets `UpdateContext({ctxIsDirty: true})` in its `OnChange`. Search and filter inputs don't: leaving a screen after a search loses nothing. `<Abbr>_btn_Initialize` and a successful save set it back to `false`.
- `<Abbr>_btn_Initialize` sets `ctxDefaultExit` (the screen's default exit, where Back and Cancel go) and `ctxLeaveTarget: ctxDefaultExit`.
- Every way out first sets `ctxLeaveTarget`, then runs `If(ctxIsDirty, Select(<Abbr>_btn_NavigateDirty), Select(<Abbr>_btn_Leave))`: Back and Cancel set `ctxLeaveTarget: ctxDefaultExit`, the app navigation sets the chosen destination (`UpdateContext({ctxLeaveTarget: gblSelectedMenu.TargetScreen})`). A navigation row with a `TargetLink` opens the link and does not leave the screen.
- `<Abbr>_btn_NavigateDirty` opens the confirmation modal with `ConfirmationModalTitles.UnsavedChanges` / `ConfirmationModalBodies.UnsavedChanges` and two rows: Stay (`fxEnum.ModalActions.Cancel`) and Leave (`fxEnum.ModalActions.Leave`), styled per the design's button roles (default: Stay outline, Leave in `fxTheme.Colors.Danger`).
- `<Abbr>_btn_Leave` clears `ctxIsDirty` and runs `Navigate(ctxLeaveTarget, ScreenTransition.None)`; it is the only place the screen navigates away. The modal's `Events` handles Leave with `Select(<Abbr>_btn_Leave)`.

The formulas are in [../templates/screen-skeleton.pa.yaml](../templates/screen-skeleton.pa.yaml).

Why: without the flag being set the guard never fires and edits are lost without a warning; with the guard in hidden buttons, Back, Cancel and the modal share one copy of it.

Bad: a dirty flag that is only ever cleared; Cancel navigating with no guard; app navigation that navigates directly and skips the guard; a separate exit modal per screen when the confirmation modal can carry Stay / Leave.

### A tappable gallery row is a transparent button over the row
Make the last child of the gallery template a button sized to the template (`X: =0`, `Y: =0`, `Width: =Parent.TemplateWidth`, `Height: =Parent.TemplateHeight`), drawn transparent, that owns `OnSelect`. Its `Text` is the row's accessible name, built from `fxAppDefaults.Strings` and the row (a `Classic/Button` reads its name from `Text`; transparent text, fill and border colours, in every state, hide it; transparent is `Color.Transparent`, a platform constant, not a palette colour). Keep a visible focus border from a theme token, and `TabIndex: =0`. When the row has its own button (an action, a menu), the overlay stops where that button starts, so the button stays tappable, e.g. `Width: =If(<btn>.Visible && !fxIsMobileLayout, <row>.X + <btn>.X, Parent.TemplateWidth)`, and the same for `Height`/`Y` when the row stacks on phone; check it by tapping in Preview.

```yaml
- RL_btn_OpenRequest:                 # last child of the template
    Control: Classic/Button
    Properties:
      Text: =$"{fxAppDefaults.Strings.AccessibleLabels.OpenRequest} {ThisItem.Title}"   # AccessibleLabels.OpenRequest: the project's own string in fxAppDefaults.Strings
      TabIndex: =0
      OnSelect: |-
        =Navigate(scr_RequestDetails, ScreenTransition.None, {ctxSelectedRequest: ThisItem})
      X: =0
      Y: =0
      Width: =Parent.TemplateWidth
      Height: =Parent.TemplateHeight
      Color: =Color.Transparent           # the same for HoverColor and PressedColor
      Fill: =Color.Transparent            # the same for HoverFill and PressedFill
      BorderColor: =Color.Transparent     # the same for HoverBorderColor and PressedBorderColor
      FocusedBorderColor: =fxTheme.Colors.Action
      BorderThickness: =0
```

Why: the whole row is one tap target with one name for screen readers, and the row's own labels and badges stay decorative. As the last child it sits on top of them.

Bad: `OnSelect` on the gallery or on each label, so the row has no accessible name and parts of it don't respond; a visible button per row when the design shows none.

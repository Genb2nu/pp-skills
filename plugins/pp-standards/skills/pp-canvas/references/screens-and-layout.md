# Screens and layout

## Contents
- The standard screen set
- The splash screen bootstrap
- Screen initialisation with hidden buttons
- Containers, not coordinates
- Modals
- Loading state
- Navigation

---

## The standard screen set

### Every app has `scr_Splash`, `scr_Home`, `scr_NonAuthorized` and `scr_Maintenance`

| Screen | Purpose |
|---|---|
| `scr_Splash` | start screen: loads roles, decides where the user goes |
| `scr_Home` | landing screen after the splash |
| `scr_NonAuthorized` | the user has no role for this app |
| `scr_Maintenance` | the app is switched off by a config flag |
| `scr_FAQ` | usual; questions and answers from configuration |
| `scr_<Thing>`, `scr_<Thing>Details`, `scr_New<Thing>`, `scr_<Name>Dashboard` | feature screens |

Why: every app needs somewhere to send users who have no access or who arrive during maintenance; without these screens they land on a half-working home screen.

---

## The splash screen bootstrap

### The splash screen runs start-up from a hidden `SS_btn_Initialize` button
Roles load first; then routing checks maintenance before roles: maintenance → home (has a role) → non-authorized.

Outline only — the valid `.pa.yaml` is [../templates/scr_Splash.pa.yaml](../templates/scr_Splash.pa.yaml):
```text
scr_Splash                         OnVisible: Select(SS_btn_Initialize)
├── SS_conv_HiddenControls         Visible: false
│   └── SS_btn_Initialize          OnSelect: the formula below
└── SS_conv_SplashContent          logo, app name, themed SVG spinner, owner text
```

`SS_btn_Initialize.OnSelect`:
```powerfx
With(
    {tmpRolesResponse: {{ORG}}_Util_GetSecurityRolesforUser.Run(fxUser.User)},
    If(
        IsBlank(tmpRolesResponse.error_message),
        ClearCollect(colUserRoles,
            ForAll(ParseJSON(tmpRolesResponse.user_roles) As tmpRole,
                {Name: Text(tmpRole.name), Role: GUID(tmpRole.roleid)})),
        fnPatchError(tmpRolesResponse.error_message, "Get security roles", JSON(tmpRolesResponse), Blank());
        Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut)
    )
);
If(
    fxConfig.'Maintenance Mode' && !fxIsUserAdmin, Navigate(scr_Maintenance, ScreenTransition.None),
    fxIsUserAdmin || fxIsUserApprover,             Navigate(scr_Home, ScreenTransition.None),
    Navigate(scr_NonAuthorized, ScreenTransition.None)
)
```

Why the hidden button:
- Per Microsoft's canvas-apps skill (`references/PowerFxGuide.md`), never `Navigate` from the start screen's `OnVisible`. `OnVisible` calls `Select`; the `Navigate` lives in the button's `OnSelect`.
- A button can be run again; a retry is `Select(SS_btn_Initialize)`.

Rules:
- Routing checks maintenance before roles, so admins can still get in while the app is down for everyone else.
- The flow result is checked (`error_message`) and failures are logged; the user is never left on a spinner.
- Splash content (logo, name, owner text) reads `fxAppDefaults.App`.

---

## Screen initialisation

### Screens load data through hidden `<Abbr>_btn_Initialize` / `<Abbr>_btn_RefreshData` buttons
Put them in a hidden `<Abbr>_conv_HiddenControls` container. `OnVisible` is `Select(<Abbr>_btn_Initialize)`; anything that reloads data (after a save, a filter change, a retry) calls `Select(<Abbr>_btn_RefreshData)`.

Why: one place for the screen's load logic, callable again from anywhere on the screen, instead of the same `ClearCollect` copied into several `OnSelect`s.

Bad: the same load formula pasted into `OnVisible`, a refresh icon and a save button.

---

## Containers, not coordinates

### Lay screens out with auto-layout containers; no `X`/`Y` outside a manual container
Containers: `conv` vertical, `conh` horizontal, `con` manual (overlays only).

The standard nest:
```text
scr_Thing
└── <Abbr>_conv_Screen            root: fills the screen, does not scroll
    ├── <Abbr>_cmp_MenuHeader     fixed header
    └── <Abbr>_conv_Content       fills the rest, scrolls (LayoutOverflowY: Scroll)
        │                         LayoutMaxWidth: fxAppDefaults.Layout.MaxContainerWidth
        ├── <Abbr>_cmp_SubPageHeader
        ├── <Abbr>_conv_<Section>
        └── <Abbr>_conh_Actions
```
- The header stays fixed; the content container owns the page scroll. An inner region (a bounded gallery) may scroll on its own.
- Starter file: [../templates/screen-skeleton.pa.yaml](../templates/screen-skeleton.pa.yaml).
- Content is capped at `fxAppDefaults.Layout.MaxContainerWidth` so it centres on wide monitors.
- Padding, gap and radius come from `fxTheme.Spacing` / `fxTheme.BorderRadius`, never a literal.
- `FillPortions: 1` on a transparent `shp_Spacer` is the standard spacer.

Why: absolute coordinates do not reflow, and every responsive rule depends on containers.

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
The button rows use the library modal's shape (`Label`, `EventParameter`, `Style`, `DisplayMode`); set `DisplayMode: DisplayMode.Edit` or the button is drawn as disabled. `Style` comes from the modal instance's `ButtonTypes` output, never a typed string. The modal instance takes `Buttons: =ctxConfirmationModalDetails.Buttons`. The library modal raises `Events` with the parameter `ButtonParam` (the selected row's `EventParameter`); the screen matches it against `fxEnum.ModalActions`:

```powerfx
Switch(ButtonParam,
    fxEnum.ModalActions.Confirm, fnSaveThing(ctxSelectedThing),
    fxEnum.ModalActions.Cancel,  false);
Self.Close()
```

- One show-variable per modal (`ctxShowConfirmationModal`, `ctxShowCriteriaModal`), never a shared `ctxShowModal` with a type field.
- The overlay fills the screen with `fxTheme.Colors.ModalBG`; the modal width is responsive (`If(fxIsMobileLayout, Parent.Width, fxAppDefaults.Layout.ModalMaxWidth)`).

---

## Loading state

### Bracket every load or save with `ctxShowLoading`
```powerfx
UpdateContext({ctxShowLoading: true});
fnSaveApproval(…);
UpdateContext({ctxShowLoading: false})
```
The loading spinner component sits in an overlay with `Visible: =ctxShowLoading`.

Why: a spinner that never clears on the error path traps the user. Make sure `false` is set on every path.

---

## Navigation

### Navigate explicitly and pass context in the call
- `Navigate(scr_Target, ScreenTransition.None)`.
- Pass screen context with the third argument: `Navigate(scr_RequestDetails, ScreenTransition.None, {ctxSelectedRequest: ThisItem})`. Use a `gbl` only when several screens need the value.
- `Back()` only where the user can arrive from exactly one place.
- Guard unsaved work:

```powerfx
If(ctxIsDirty,
    UpdateContext({ctxShowExitConfirmationModal: true}),
    Navigate(scr_Home, ScreenTransition.None))
```

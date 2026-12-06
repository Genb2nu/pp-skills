# Build practices

How we write a screen's data work. This is practice, not an enforced standard: a reviewer does not fail a screen for not using it, but this is how we build. (The splash screen's `SS_btn_Initialize` is different: it is part of the required splash in `pp-canvas`.)

## Contents
- Data work runs in hidden buttons
- Initialize resets the screen
- Shared actions are hidden buttons too
- Hidden labels can hold state
- Screens with no data work have no hidden container

## Data work runs in hidden buttons
Load and refresh logic, and actions several controls share, live in buttons inside a hidden `<Abbr>_conv_HiddenControls` container (`Visible: =false`), the first child of the screen. The screen's `OnVisible` only selects them; `OnHidden` only resets the screen's modal flags.

```text
scr_RequestDetails                 OnVisible: Select(RD_btn_Initialize)
├── RD_conv_HiddenControls         Visible: false
│   ├── RD_btn_Initialize          resets the screen, then loads its data
│   ├── RD_btn_RefreshData         reloads the data (after a save, a filter change, a retry)
│   ├── RD_btn_NavigateDirty       the unsaved-work guard: asks Stay or Leave
│   └── RD_btn_Leave               navigates to ctxLeaveTarget (Back, Cancel and the navigation all use it)
└── RD_conv_Screen                 the visible screen
```

Anything that reloads data calls `Select(RD_btn_RefreshData)`.

Why: one place for each piece of logic, callable again from anywhere on the screen (a refresh icon, Retry, after a save), instead of the same `ClearCollect` copied into `OnVisible` and several `OnSelect`s. A button can be selected again; `OnVisible` cannot.

Good: `OnVisible: =Select(RD_btn_Initialize)`.
Bad: `Refresh`, `ClearCollect` and `Set` written straight into `OnVisible`; the same load formula pasted into `OnVisible`, a refresh icon and a save button.

Hidden buttons carry an `AccessibleLabel` naming their job, or the accessibility checker flags them (`pp-canvas` → `templates/screen-skeleton.pa.yaml`).

## Initialize resets the screen
`<Abbr>_btn_Initialize` resets the screen's context variables and `Reset`s every input (`Reset(RD_txt_Title); Reset(RD_dtp_DueDate); …`), then loads the data. It is also where the standards' resets go: old validation messages (`pp-canvas` → `references/error-handling.md`), the dirty flag and the default leave target (`pp-canvas` → `references/screens-and-layout.md`, *Navigation*).

Why: inputs keep what was typed on the last visit, so without the reset the next record opens showing the previous record's edits.

## Shared actions are hidden buttons too
An action more than one control runs (the unsaved-work guard's `NavigateDirty` and `Leave`, run from Back, Cancel and the navigation) is a hidden button that each control `Select`s. The save itself is a function, `fnSave<Thing>`, which the confirmation modal calls directly (`pp-canvas` → `templates/screen-skeleton.pa.yaml`). The guard itself is the standard in `pp-canvas` → `references/screens-and-layout.md` (*Navigation*).

## Hidden labels can hold state
A value several formulas read and that belongs to one screen or one gallery row (a dirty flag, a row's computed score) may be a hidden label in the hidden container or in the row, read by name. Prefer a context variable when one formula sets it and others read it.

## Screens with no data work have no hidden container
A screen that loads and saves nothing (FAQ from configuration, `scr_Maintenance`, `scr_NonAuthorized`) has no hidden container.

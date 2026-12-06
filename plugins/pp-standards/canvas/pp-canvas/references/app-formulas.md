# App.Formulas and app properties

## Contents
- Why App.Formulas and no App.OnStart
- Load only what the app uses
- What App.Formulas depends on
- Section order
- fxAppDefaults — developer constants
- fxConfig — business configuration
- fxUser and role flags
- fxEnum
- fxMenuItems — navigation as data
- fxRegex
- User-defined functions and types
- App properties

---

### **MUST** No `App.OnStart`
Configuration, roles, theme, enums and data loaders live in `App.Formulas` as named formulas and user-defined functions. Start-up work that must run in order (calling a flow, collecting roles, deciding where to go) runs in the splash screen's hidden initialise button.

Why: named formulas are lazy and always current — they cost nothing until read and never go stale — while `OnStart` delays every launch and its values go stale.

Bad:
```powerfx
App.OnStart: Set(gblTheme, {…}); ClearCollect(colConfig, {{APP}}_Configs)
```

---

## Load only what the app uses

### The template and this reference are a menu, not a set to copy whole
Paste the standard skeleton (sections, `fxAppDefaults` with the strings the standard screens read and the layout values the project's screens read, `fxConfig`, roles, layout, `fxEnum`, menu, `fxTheme` filled from the project's palette, `fxSVG`, the logging and colour functions), then add an entry only when a feature in this app uses it. Entries marked `Feature:` in the template are examples: delete each one no feature uses.

Why: unused entries cost reading time in a property that runs to hundreds of lines, and every reader assumes they matter. A word-count placeholder in an app with no word limit sends the next developer looking for the feature.

Good: the app has a word limit on a comment field, so `Placeholders.WordCount` and `fxRegex.Word` go in with that feature.

Bad: `Placeholders.WordCount`, `fxRegex.Word`, `Layout.BadgeHeight` and `Strings.SectionTitles` pasted into an app that never counts words or shows a badge.

---

## What App.Formulas depends on

### Know what `App.Formulas` reads outside itself
The standard formulas read things outside `App.Formulas`:

| Dependency | Read by |
|---|---|
| `{{APP}}_Configs` table, with Key and the columns of the patterns the project has (*fxConfig* below) | `fxConfig`, the splash routing |
| the `Users` table | `fxUser` |
| with Security roles: the roles utility flow (`{{ORG}}_Util_GetSecurityRolesforUser`) | `colUserRoles` (filled by the splash), the role flags |
| `{{APP}}_Errors` table | `fnPatchError`, `fnPatchErrorFromErrorsObject`, `App.OnError` |
| the logo image in Media | `fxAppDefaults.App.Logo`, the splash |
| `scr_Splash`, `scr_Home` (every app); `scr_NonAuthorized` with Security roles; `scr_Maintenance` with Maintenance (`AGENTS.md` → *Design*) | `StartScreen`, the splash routing, `fxMenuItems` |

`Users` has no placeholder: it always exists in Dataverse, and `fxUser` is read by the splash and every error log. If it is not in the app yet, ask the user to add it as a data source before you paste `App.Formulas`.

`scr_Splash` and `scr_Home` are always built; `scr_NonAuthorized` and `scr_Maintenance` only with their pattern; other screens only when asked or in the design. Until a dependency exists, keep the app compiling with a `// TODO:` placeholder and list each placeholder in your reply:
- logo not in Media yet: `Logo: ""` with `// TODO: add the logo to Media and reference it`;
- no-access image not supplied yet (Security roles): an `fxSVG` icon recoloured with a neutral token (`NonAuthorizedImage: fnOverrideSVGColor(fxSVG.<Icon>, fxTheme.Colors.<neutral token>)`) with `// TODO: replace with the no-access image from Media`, because `""` shows nothing;
- config table missing: a stand-in record with Key and only the columns this app's patterns read, `fxConfig = { Key: fxAppDefaults.EnvironmentVariables.ConfigKey }; // TODO: create {{APP}}_Configs, then restore the LookUp` (add `'Maintenance Mode': false` with Maintenance);
- Errors table missing: `fnPatchError`, `fnPatchErrorFromErrorsObject` and `App.OnError` keep their shape and `Collect` into a collection `colErrorLog` with the same column names instead of `{{APP}}_Errors`, each with `// TODO: add {{APP}}_Errors, then write to it again`; say in your reply that errors are kept only for the session until the table exists;
- roles flow missing (Security roles): in `SS_btn_Initialize`, replace the flow call with an empty `colUserRoles`, `ClearCollect(colUserRoles, Filter(Table({ Name: "", Role: GUID() }), false)); // TODO: replace with the {{ORG}}_Util_GetSecurityRolesforUser call`; say in your reply that until then every user is routed to `scr_NonAuthorized`;
- a standard config column missing: derive it once as a named formula beside `fxConfig` (`fxIsMaintenanceMode = false; // TODO: add Maintenance Mode to {{APP}}_Configs`) and read that name;
- an optional screen (`scr_Maintenance`, `scr_FAQ`) the project has: start `scr_Maintenance` from its template, `scr_FAQ` from the feature-screen skeleton; one it doesn't have: leave out its menu row and route.

Bad: leaving out `scr_NonAuthorized` in an app with Security roles, or building it in one without; a `scr_NonAuthorized` that reads a table or `fxConfig`; building `scr_Maintenance` for a project without maintenance mode; or pasting formulas that reference a table that isn't in the app and reporting "set up".

---

## Section order

Keep `App.Formulas` in banner sections, in this order. The banners are the only navigation in a property that runs to hundreds of lines.

```powerfx
//-----Configs-----//              fxAppDefaults, fxConfig, derived config values
//-----User Information-----//     fxUser, role flags
//-----Layout-----//               fxDesignScale, fxAppScreenSize, fxIsMobileLayout
//-----ENUM-----//                 fxEnum
//-----Navigation-----//           fxMenuItems, fxCurrentUserMenuItems
//-----Themes-----//               fxTheme
//-----SVG-----//                  fxSVG, fxSpinnerImage
//-----Regex-----//                fxRegex
//-----Screen Abbreviations-----//  comment listing every screen and its abbreviation
//-----User Defined Types-----//   type*
//-----User Defined Functions-----// fn*
```

---

## `fxAppDefaults` — developer constants

### **MUST** User-facing text, formats, timeouts and layout constants come from `fxAppDefaults`
Things a developer changes and ships with the app. No literal message text, timeout or magic number in a screen.

```powerfx
fxAppDefaults = {
    App: { Name: "{{APP}}", Logo: 'main_icon' },
    DateFormat: { ShortDate: "d mmm yyyy", LongDate: "dd mmmm, yyyy", FlowFormat: "yyyy-mm-dd" },
    EnvironmentVariables: { ConfigKey: "Config" },
    Layout: { ModalMaxWidth: 320 * fxDesignScale, SpinnerSize: 48 * fxDesignScale, … },   // values from the design; these are placeholders
    NotificationTimeOut: 5000,
    Roles: { Admin: "{{ORG}}_{{APP}} Admin", Approver: "{{ORG}}_{{APP}} Approver" },
    Placeholders: { WordCount: "{WordCount}" },
    Strings: {
        Notifications: { ErrorOccurred: "An error has occurred. Please try again or contact an administrator.", … },
        ErrorLogFailed: "Failed to report the error.",
        …
    }
};
```

- `DateFormat.FlowFormat` is always `yyyy-mm-dd`. Dates sent to a flow use it; a locale-formatted date breaks the flow.
- **Standard** date pickers can't take a custom format such as `ShortDate` (the library `cmp_Datepicker` can: `pp-canvas-components`): give them the closest built-in format, and accept that a picker and a label may show a date slightly differently.
- `Roles` (Security roles only) holds security role names exactly as in Dataverse. A typo silently denies everyone, so copy, don't type.
- `Placeholders` (only when a feature needs it) holds tokens substituted into configurable text, e.g. `Substitute(fxConfig.'Word Limit Message', fxAppDefaults.Placeholders.WordCount, Text(tmpCount))`.
- `App` holds what the design shows on the splash and no-access screens (name, logo; an owner credit only when the design shows one).
- `Layout` holds every fixed pixel value a screen needs, each a Tablet-layout base value times `fxDesignScale`. The values come from the project's design. Add the app's own values (row heights, widths, a content width cap) here, never as literals in a screen. In a library project, `SubPageHeaderHeight` sizes `cmp_SubPageHeader` and `MenuMaxExpandedHeight` sets `cmp_MenuHeader`'s `MaxExpandedHeight`; leave them out otherwise.
- The themed loading spinner is the named formula `fxSpinnerImage`, after `fxSVG` in the SVG section: screens pass it to their loading overlay (`SpinnerImage: =fxSpinnerImage` on the library `cmp_LoadingSpinner`) and the splash shows it in an Image control. Its SVG and colours are in `pp-canvas-visuals` → `references/generated-graphics.md`; never paste the SVG into a screen.

Bad:
```powerfx
Notify("Saved!", NotificationType.Success, 5000)
```

---

## `fxConfig` — business configuration

### Business settings come from the config table through `fxConfig`
Anything the business may change without a release lives in the `{{APP}}_Configs` table, one row per environment, selected by the config key.

```powerfx
fxConfig = LookUp(
    {{APP}}_Configs,
    Key = fxAppDefaults.EnvironmentVariables.ConfigKey
);
```

Every config table has Key; a pattern adds its column only when the project has that pattern; add the app's own business settings beside them:

| Column | Type | Kind | Holds |
|---|---|---|---|
| Key | text | baseline | identifies the row; matches `fxAppDefaults.EnvironmentVariables.ConfigKey` |
| Maintenance Mode | yes/no | pattern: Maintenance | on: the splash sends everyone (except admins, with Security roles) to `scr_Maintenance` |
| Environment is UAT | yes/no | pattern: Persona switch | on only in test environments; shows the persona switch |

Read values as `fxConfig.'Column Display Name'`. If a value needs parsing (split a list, trim), derive it once as its own named formula next to `fxConfig`, not at every use.

### A config table that differs from the standard columns: derive the value once beside `fxConfig`
If a standard column is missing, derive the value once as a named formula next to `fxConfig` with a `// TODO:`, read that name everywhere, and tell the user. If a yes/no setting is a Yes/No **choice** rather than a boolean, compare it with its choice value once, in the same place.

Good:
```powerfx
fxIsMaintenanceMode = false;   // TODO: add Maintenance Mode (Yes/No) to {{APP}}_Configs, then read fxConfig.'Maintenance Mode'
fxIsUATEnvironment  = fxConfig.'Environment is UAT' = 'Environment is UAT ({{APP}}_Configs)'.Yes;   // a Yes/No choice
```

Bad:
```powerfx
If(fxConfig.'Maintenance Mode' && !fxIsUserAdmin, …)   // the column doesn't exist: the app does not compile
If(fxConfig.'Environment is UAT', …)                    // a choice used as a boolean
```

`fxAppDefaults` = what a developer changes. `fxConfig` = what the business changes. Never put a business setting in `fxAppDefaults`.

---

## `fxUser` and role flags

### Identify the user by Entra object ID and expose one flag per role
Every app has `fxUser`. The role flags, `Roles` in `fxAppDefaults` and `colUserRoles` come with Security roles only.

```powerfx
fxUser = LookUp(Users, 'Azure AD Object ID' = User().EntraObjectId);

fxIsUserAdmin    = fxAppDefaults.Roles.Admin    in colUserRoles.Name;
fxIsUserApprover = fxAppDefaults.Roles.Approver in colUserRoles.Name;
```
- Match on object ID, never on email: email changes, object ID does not.
- `colUserRoles` is filled by the splash screen from the roles utility flow. The app checker reports `CollectingReadOnlyTable` on that `ClearCollect` and suggests a named formula; a named formula cannot call a flow, so we accept the warning. The same warning on a sample-data loader (`error-handling.md`, *Sample data*) is accepted too, until the real table replaces it.
- Screens test the flags, never `colUserRoles` directly.

---

## `fxEnum`

### Any value compared more than once becomes an `fxEnum` member
A typo in `fxEnum.MenuNames.Hme` is a build error; a typo in `"Hme"` is a bug found in testing.

```powerfx
fxEnum = {
    MenuNames:  { Home: "Home", Dashboard: "Dashboard", FAQ: "FAQ" },
    ModalActions: { Cancel: "Cancel", Confirm: "Confirm", Leave: "Leave" },
    ScreenBreakPoints: { SM: 540 * fxDesignScale, MD: 1124 * fxDesignScale },   // default; the design's values when it gives them
    ScreenSizes: { Mobile: 1, Tablet: 2, Desktop: 3 }
};
```

---

## `fxMenuItems` — navigation as data

### The menu is a table in `fxMenuItems`; visibility is an expression
```powerfx
// MenuNames.Dashboard, fxSVG.DataPie and scr_Dashboard are the project's own additions
fxMenuItems = Table(
    { MenuName: fxEnum.MenuNames.Home,      MenuIcon: fnOverrideSVGColor(fxSVG.Home, fxTheme.Colors.Neutral200),    IsVisible: true,
      TargetScreen: scr_Home,      TargetLink: "" },
    { MenuName: fxEnum.MenuNames.Dashboard, MenuIcon: fnOverrideSVGColor(fxSVG.DataPie, fxTheme.Colors.Neutral200), IsVisible: fxIsUserAdmin,
      TargetScreen: scr_Dashboard, TargetLink: "" }
);
fxCurrentUserMenuItems = ShowColumns(Filter(fxMenuItems, IsVisible), MenuName, MenuIcon, TargetScreen, TargetLink);
```
- A row has a `TargetScreen` or a `TargetLink`, not both.
- Every row's `TargetScreen` must exist: the template's `scr_FAQ` row is optional and is deleted when the app has no FAQ screen.
- The navigation control (per the project's design) binds to `fxCurrentUserMenuItems` and never filters itself. `ShowColumns` passes exactly the columns that control's items input declares (`cmp_MenuHeader`'s `MenuItems` in a library project, `pp-canvas-components` → `library-catalog.md`).
- Icons are recoloured with a theme token when the row is built (`fnOverrideSVGColor`); which token is the design's.
- When the navigation shows which destination is selected, add a `MenuIconSelected` column (the same icon recoloured with the design's selected token, e.g. `fxTheme.Colors.Action`), or recolour inside the navigation component. When it shows text, add a `MenuLabel` column from `fxAppDefaults.Strings`. Add both to the `ShowColumns` list when the navigation control declares them.
- Its `OnChange` sets `gblSelectedMenu`, then navigates or opens the link: `Set(gblSelectedMenu, Self.SelectedMenu); If(IsBlank(gblSelectedMenu.TargetLink), Navigate(gblSelectedMenu.TargetScreen, ScreenTransition.None), Launch(gblSelectedMenu.TargetLink))`.

---

## `fxRegex`

### Every pattern lives in `fxRegex`
One home per pattern. Remember that Power Fx string escaping applies before the regex sees it.

```powerfx
fxRegex = { Word: "[^\r\n\t\s/.,]+[\r\n\t\s/.,]*" };
```

---

## User-defined functions and types

### Repeated logic becomes an `fn` function with a declared type
- Data loaders: `fnCollect<Thing>(…): Void`.
- Saves: `fnSave<Thing>(…): Boolean` containing the save idiom from `error-handling.md`; returns `true` when the save worked.
- Validation: `fnValidate<Thing>(scpRecord): typeValidationError` returning a table of problems.
- Shared types are declared once: `typeValidationError`, `type<Thing>`.

Use `$"…{expression}…"` interpolation instead of `&` chains for readable text.

---

## App properties

### Set these on every app
| Property | Value |
|---|---|
| `StartScreen` | `scr_Splash` |
| `ConfirmExit` | `true`, with `ConfirmExitMessage` from `fxAppDefaults.Strings`. Deliberately always on: the dirty flag is a screen-scoped `ctxIsDirty`, which `App.ConfirmExit` cannot read, so we accept the prompt on every exit |
| `MinScreenWidth` / `MinScreenHeight` | `360 * fxDesignScale` / `360 * fxDesignScale` (the app's coordinates, doubled in a Phone-layout app) |
| Display settings | Scale to fit **off**, lock aspect ratio **off**, lock orientation **off** |
| `OnError` | see `error-handling.md` |

Why scale to fit is off: with it on, the app shrinks a desktop layout instead of reflowing, and every responsive formula is inert.

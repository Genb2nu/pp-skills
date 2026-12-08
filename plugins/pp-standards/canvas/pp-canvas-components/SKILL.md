---
name: pp-canvas-components
description: Building, consuming, choosing or importing a Power Apps canvas component, the component library, component custom properties, and the app theme (fxTheme design tokens - colours, spacing, typography, border radius). Our team's standard for the component contract, the library catalog and theme tokens. Use when creating or editing a cmp_ component, adding a component instance to a screen, deciding whether something should be a component, or setting any colour, font size, padding or gap. Used alongside Microsoft's `canvas-app` skill (canvas-apps plugin) and together with our core pp-canvas skill.
---

# Canvas components and theme (our team)

Microsoft's canvas-apps skills say **what is possible and how to build it**. This skill says **how our team builds and consumes canvas components and how every colour, size and gap comes from the theme**. Apply both. If Microsoft's canvas-apps skill and ours disagree, ours wins — see "Where we differ" below.

Also apply the core `pp-canvas` skill for naming, error handling and app structure — those rules are not repeated here.

When editing an existing app, keep its existing names and component versions unless asked to change them; apply these rules to everything you add. If the project has `docs/project-conventions.md` (an adopted project), read it first: where it differs from this skill, the project's way wins, also for what you add; this skill fills only what it doesn't cover.

## Must-follow rules

### Theme — [references/theme.md](references/theme.md)
- **MUST** One `fxTheme` record in `App.Formulas` holds every colour, font, font size, radius and spacing value. Its colour tokens are named as the project's design-system palette names them, and it loads only the colours the app uses. In a library project it also holds every token the library's `AppTheme` expects; never a second theme record for the library.
- **MUST** No colour literals (`RGBA`, `ColorValue`, hex, `Color.<Name>`) in screen or control properties; colours come from `fxTheme.Colors`. Only `Color.Transparent` is allowed: a platform constant meaning "no colour", not a palette colour, so it never becomes an `fxTheme` token.
- The only accepted colour literals are the `fxTheme` record itself, a component's default `AppTheme` record, the `#000000` placeholder fill in `fxSVG` icons, and a neutral placeholder fill in a component's default icon.
- Padding, gap and offsets from `fxTheme.Spacing`; corner radius from `fxTheme.BorderRadius` (the project's scale plus its semantic mapping: `Button`, `Card` … → a step); font and size from `fxTheme.Typography`.
- The `Size` of classic controls (`Classic/Label`, `Classic/Button` …) and HTML text controls multiplies by `fxTheme.Other.PxToPtConversionFactor`; modern controls take the theme size as it is; pixel sizes inside HTML/CSS markup take no factor.
- Use a semantic alias (`Link`, `ScreenBG`, `Action`, `Danger`, `ModalBG`) where one exists; status ramps only for status. Text on a status tint is the darkest step of that hue the design gives and must reach 4.5:1 contrast on the fill; if none does, ask the design owner. A status shown in more than one place maps to its colours once, in `App.Formulas`.
- Need a value that is not in the theme? Add a token to `fxTheme`, its value from the project's design system (ask the design owner if it has none) — never a one-off literal, never a hex value you picked.

### Consuming a component — [references/using-a-component.md](references/using-a-component.md)
- **MUST** Every instance of a component with an `AppTheme` input gets `AppTheme: =fxTheme` — never a pasted copy of the theme record.
- **MUST** An instance sets every input it relies on; an omitted input is blank, not the component's default (Microsoft's `references/ControlGuide.md`: required properties must be provided). Exception: leave `ComponentStyle` unset when the component reads it through `Coalesce` and you override nothing.
- A component instance in an auto-layout container sets `LayoutMinWidth: =0` and `LayoutMinHeight: =0` (default 640 × 640).
- Follow the project's design: use the team component library only when the project uses it (project `AGENTS.md`; ask if it doesn't say). Then check the [library catalog](references/library-catalog.md) before building; import from the library rather than copy. Library not in the app: ask the user; if it is unavailable, use standard controls marked `// TODO: replace with library cmp_<Name>` (catalog).
- Library instances set every input `describe_control` lists as Required; older components get their default `ComponentStyle` record pasted from a Studio-inserted instance, never `={}` or `=Blank()`.
- `compile_canvas` "unexpected error" with no control named: check for a library token missing from `fxTheme`, a `={}` or `=Blank()` record input, or a table input with different columns (`ShowColumns`) ([theme.md](references/theme.md)).
- Set enum inputs from the component's own output (`Self.ButtonTypes.PrimaryFilled`), never a typed string (exception: the status-to-colour map in `App.Formulas` holds the member's text, `BadgeStatus: "Success"`, because `App.Formulas` cannot read an instance's output; see [theme.md](references/theme.md)).
- **MUST** Components stay sealed: theme, style, layout, icons, data and user-facing text come in through inputs (`AppTheme: =fxTheme`, `IsMobileLayout: =fxIsMobileLayout`; fixed UI text such as titles, button labels and accessible labels from `fxAppDefaults.Strings`, data text such as a status's display name from the data); "Access app scope" stays off.
- The screen decides validation messages and passes them to `ErrorMessage`; it also does the saving and error logging.
- Make something a component when it repeats three times on one screen, or twice across screens — never for something inside a gallery or form row; components can't go there.

### Building a component — [references/building-a-component.md](references/building-a-component.md)
- **MUST** Inputs `AppTheme` (Record; default is a theme record with all five groups and every token the component reads — a library component: every token the library reads) and `ComponentStyle` (Record, defaults derived from `Self.AppTheme`).
- **MUST** Components never save data, call flows or log errors; they raise events and the host acts. They never run `Download` or `Launch` either: raise an event (`OnDownloadSelect`) and the screen acts.
- Name `cmp_PascalCase`; controls inside `<type>_<ComponentStem><Part>` (`lbl_DataTileHeader`) with no screen abbreviation, because control names are unique across the whole app.
- Variables inside a component are set with `Set` (components don't support `UpdateContext`) and named `var` + PascalCase.
- Custom properties PascalCase; events `On<Event>`; booleans `Is*` / `Allow*` / `Enable*` (`Show*` only for an input that shows or hides one part); enum outputs plural nouns; internal computed tables `*_Internal`, built only from inputs and read only inside the same component (`Self.<Name>_Internal` in the component's own properties, `cmp_<Name>.<Name>_Internal` in its child controls), never from another output's formula by component name.
- A `Table` input's default is literal rows; theme values are applied inside the component.
- Every component and every custom property has a real Description (units, blank/0 meaning).
- `AllowCustomization` is set per requirement, on library components only; app components leave it out.
- `ComponentHeight` output whenever height depends on content; it and any "has data" output come from `CountRows` of the input, never a gallery's `AllItems` (Microsoft's `references/CreateGalleryLayout.md`).
- A root card with a drop shadow or a border is inset inside the component on all four sides (a spacing token), and `ComponentHeight` adds that room: the component's bounds clip the shadow otherwise (`references/building-a-component.md`).
- Fixed sizes inside a component (icon size, button width, tap area) derive from `Self.AppTheme` tokens, never literals.
- Events carry parameters when one event serves many items; actions (`Close`, `Clear`, `Focus`) for what the host triggers.
- Inputs that re-initialise internal state set `RaiseOnReset`; `OnReset` re-initialises from inputs.
- Read `ComponentStyle` fields with `Coalesce(..., <theme token>)` so callers can pass partial records.

## Where to read more

| When you are… | Read |
|---|---|
| Setting any colour, font, size, radius, padding or gap; editing `fxTheme`; adding a token | [references/theme.md](references/theme.md) |
| Building or changing a component, or adding custom properties | [references/building-a-component.md](references/building-a-component.md) |
| Placing a component on a screen, or deciding whether to build one | [references/using-a-component.md](references/using-a-component.md) |
| Choosing which library component to use, or wiring its inputs, outputs and events | [references/library-catalog.md](references/library-catalog.md) |
| Creating a new component — start from the template | [templates/cmp_Component.pa.yaml](templates/cmp_Component.pa.yaml) |
| Seeing an example `fxTheme` record (placeholder values) | `pp-canvas` → `templates/App.Formulas.fx` (Themes section) |
| Using the loading spinner, an alert or a modal | [references/using-a-component.md](references/using-a-component.md#overlay-and-feedback-contracts) and [references/library-catalog.md](references/library-catalog.md) |

## Where we differ from Microsoft's canvas-app skill

| Microsoft's canvas-apps skill says | Our rule |
|---|---|
| "Commit to a Palette: use `Color` constants or custom `RGBA()` values consistently" (`references/DesignGuide.md`); plan palettes as `RGBA(...)` values (`references/SharedPlanArtifact.md`); "Use RGBA with alpha < 1 for overlays" (`references/DesignGuide.md`) | No colour literals in screens or controls. The palette is `fxTheme.Colors`; reference tokens, e.g. `Fill: =fxTheme.Colors.Neutral00`. Transparent overlays use `ModalBG` / `SpinnerBG`, or a new alpha token in `fxTheme` |
| Status badges use `ModernBadge` with `Appearance` and `ThemeColor: =BadgeColor.<X>` (`references/ControlGuide.md`) | Badge colours come from the `fxTheme` status ramps (the light tint as fill; as text, the darkest step of the hue that reaches 4.5:1 on it, `200` in the example vocabulary); the badge itself is a container and label shaped per the design (default pill), as `pp-canvas-visuals` describes |
| Transparent fill as `Fill: =RGBA(0,0,0,0)` (`references/ControlGuide.md`) | `Color.Transparent` |
| "Vary Themes … try dark themes, colored backgrounds" per screen (`references/DesignGuide.md`) | The look comes from the app's `fxTheme`; never invent a screen-local palette |
| In a container height formula, write padding and gap "as the literal numbers you set on this container" (`references/QAChecks.md`) | Padding and gap are `fxTheme.Spacing` tokens; repeat the same token in the height formula, e.g. `=fxTheme.Spacing.M * 2 + lbl_Title.Height` |
| "The `Default` shown for a property is the value the property takes when it is omitted from the YAML … Omit other properties to accept their default" (`references/ControlGuide.md`) | On a canvas component instance, an omitted custom input is written back blank (`ShowLegend: =`), not the component's default: set every input whose value matters. Only `ComponentStyle` on a component that reads it with `Coalesce` may be left unset |
| `ModernButton` over `Classic/Button` (`references/DesignGuide.md`) | Inside a component, buttons whose fill and text colour per state (`PressedFill`, `DisabledFill` …) come from `ComponentStyle` are `Classic/Button` (`Size` × `PxToPtConversionFactor`, its `Text` is the accessible name), as in the component template |
| Use `ModernButton`, `ModernTabList` for in-screen tabs and a row of `ModernButton`s for cross-screen navigation; don't rebuild `ModernTabList` from primitives (`references/ControlGuide.md`, `references/DesignGuide.md`) | In a project that uses the component library, visible buttons, in-screen tabs and app navigation come from it (`cmp_Button`, `cmp_Tabs`, `cmp_MenuHeader`) so those apps look the same. Native controls where the catalog has no component, and inside gallery rows, where components can't go |

When you pass styling to Microsoft's builder agents, give them `fxTheme` token references, not RGBA values or pixel literals.

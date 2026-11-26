# Canvas skills — review 2026-11-27

Branch `review-canvas-2026-11-27`, made from `main` (a33d668). It merges `test-pp-canvas-2026-11-27`, `test-pp-canvas-components-2026-11-27` and `test-pp-canvas-visuals-2026-11-27` (each with `--no-ff`, history kept), then adds the cross-skill fixes. The three merges had no textual conflicts. The cross-skill contradictions were fixed by hand afterwards (see "Integration changes").

Checks on this branch: `claude plugin validate .` and `claude plugin validate plugins/pp-standards` pass. All four `.pa.yaml` templates parse. `SKILL.md` lengths are 119 / 68 / 100 lines. Every relative link resolves. No client, organisation or app names. No hex value in the plugin matches a production colour (only `#000000` / `#FFFFFF` overlap).

---

## pp-canvas

**Test rounds:** r1 *Ready after fixes* (breakpoints only fit Phone-layout apps; save idiom logged twice). r2 *Ready after fixes* (`fxDesignScale` did not scale `fxAppDefaults.Layout`). r3 *Ready after fixes* (`ctxIsDirty` never set; `Confirm()` clash not listed; checker warnings on templates). The r3 fixes are applied but have not been re-tested.

**Changed since `main`:**
- `fxDesignScale` (1 = Tablet layout, 2 = Phone layout) is its own named formula. It scales the breakpoints (SM 540, MD 1124), every `fxTheme` size, spacing and radius, and every pixel value in `fxAppDefaults.Layout`. The project's `AGENTS.md` records the layout.
- Saves: `IfError(Patch(...))` logs the `Errors()` rows and notifies once. `fnSave<Thing>` returns `Boolean`. `App.OnError` and `fnPatchErrorFromErrorsObject` write in one `Collect`.
- Submit builds the record once, validates it into `ctxValidationErrors` (Keys are `fxEnum.<Thing>Fields`) and saves only when it is valid.
- Unsaved-work guard: `ctxIsDirty` is set in `OnChange`. Back and Cancel go through `NavigateDirty` / `Leave`, and the modal offers Stay / Leave (`fxEnum.ModalActions.Leave`).
- Confirmations are `cmp_Modal`, never `Confirm()` ("Where we differ" row).
- Templates: `OnHidden` resets the modal flags; `LayoutMinWidth`/`LayoutMinHeight` are 0; explicit `FillPortions`; `AccessibleLabel` on text and images; `SubPageHeaderHeight`; strings for fallback screens, buttons and error messages.
- Agents check the component-library catalog before placing controls, and copy `Control:` values from `describe_control`. The YAML rules are now must-follow. There are more "Where we differ" rows.
- Integration: `fxSpinnerImage` added to `App.Formulas.fx` after `fxSVG`. The splash and the skeleton spinner use it. Both `fxSpinnerImage` and `SubPageHeaderHeight` are documented in `app-formulas.md`. Project-owned names in the examples are now marked.

## pp-canvas-components

**Test rounds:** r1 *Ready after fixes* (`UpdateContext` in components; components in galleries; catalog clashes with Microsoft). r2 *Ready after fixes* (the core skill allowed `UpdateContext`; the status-colour guidance contradicted itself; no rule for `ModernBadge` colours). The r2 fixes are applied but have not been re-tested. There was no r3.

**Changed since `main`:**
- Inside components, variables use `Set`, never `UpdateContext`. No components in gallery or form rows.
- `describe_control` decides instance properties, the library unique name and `Control:` values. `Description` replaces the deprecated `DisplayName`.
- Status colours are mapped once (`fxStatusStyles`, project-owned, in `App.Formulas`). A new status gets a full `10/50/100/200` ramp, and project ramps stay out of the library. Badges are a pill container, not `ModernBadge` `ThemeColor` ("Where we differ" row).
- Partial `ComponentStyle` records are allowed. Modal examples guard the save, clear `ctxIsDirty` and handle Leave. `ComponentWidth` sits next to `ComponentHeight`. `XX_` placeholders, block-scalar examples, and button / tab / navigation and RGBA "Where we differ" rows.
- Integration: the catalog gains a chart row (the `cmp_PieChart` / `cmp_GroupedBarChart` / `cmp_StackedBarChart` app components from `pp-canvas-visuals`) and says that a badge used on two or more screens is `cmp_StatusBadge`.
- Integration: the `theme.md` radius and spacing tables now show base values × `fxDesignScale`. The fixed-size rule now says: at app level use `fxAppDefaults.Layout`; inside a component, literal `ComponentStyle` defaults; icons use `Spacing.'3XL'`. The `component-contract.md` text and the template comment explain the literal default `AppTheme` numbers.

## pp-canvas-visuals

**Test rounds:** r1 *Ready after fixes* (step progress bypassed `cmp_Stepper`; font quotes; text measuring). r2 *Ready after fixes* (font quotes could blank every chart; four examples broke our own or Microsoft's rules). r3 *Ready after fixes* (spinner templates; 44px touch target; legend pitch; empty-text contrast). The r3 fixes are applied but have not been re-tested.

**Changed since `main`:**
- Wizard progress uses `cmp_Stepper`. SVG bars are only for tables and dashboards. Chart components are app components, built per app.
- The `viewBox` rule is limited to charts, bars and gauges. Font quotes are stripped in SVG, and labels and `EmptyText` are escaped.
- Text measuring applies the px-to-pt factor and a numeric weight. Badge component: `StatusTypes` enum output, `ComponentWidth`, and `ComponentStyle.Height` / `PaddingX` defaults.
- Chart images: an accessible label with the values, and `TabIndex: =-1`. There is one `fxSpinnerImage` formula.
- Chart `ComponentStyle` colour fields (`BackgroundColor`, `TitleColor`, `SubtitleColor`, `GridColor`, `EmptyColor`) are read with `Coalesce`. Legend rows are spaced from the legend text size. Empty-state text uses `SubColor` (4.5:1).
- Tappable icons get a tap area of at least `44 * fxDesignScale`, with `TabIndex` 0 and a label, per Microsoft's `TouchTarget44`. Check `fxSVG` before adding an icon.
- Read-only chart data is derived in a named formula or in the input, not collected. The rule cites Learn ("optimize app load") and the app checker's `CollectingReadOnlyTable`, which the pp-canvas r3 live run reported.
- Integration: icon sizing inside components follows the template (`ComponentStyle.Icon.Size`).

---

## Integration changes (cross-skill)

1. `fxSpinnerImage` is in `App.Formulas.fx`, with exactly the SVG from `generated-graphics.md`. `SubPageHeaderHeight: 48 * fxDesignScale` was already there. Both are documented in `app-formulas.md`.
2. `scr_Splash.pa.yaml`: `SS_img_Spinner.Image: =fxSpinnerImage`, and the comment is updated.
3. `screen-skeleton.pa.yaml`: `XX_cmp_LoadingSpinner` gets `SpinnerImage: =fxSpinnerImage`. The `component-contract.md` example already had it.
4. `library-catalog.md`: added the chart row, and the badge row now names `cmp_StatusBadge`.
5. Scale: the `theme.md` tables show base × `fxDesignScale`. The component default `AppTheme` literals are unchanged and now explained. See decision 1: they are Phone-layout values, not Tablet base values.
6. The reports listed no other cross-skill items. The consistency pass made these fixes:
   - `theme.md` said fixed control sizes are literals, which contradicted `pp-canvas` ("no magic number in a screen") and the visuals icon rule. Reworded.
   - Visuals said the component template's icon size is `AppTheme.Spacing.'3XL'`, but the template has `ComponentStyle.Icon.Size` with a literal 32. The visuals text now matches the template.
   - Visuals used `ComponentStyle.IconSize`; the template uses `Icon.Size`. Aligned.
   - `charts.md` dropped the app-checker rule name that `pp-canvas` cites; restored it, with its source.
   - `fxStatusStyles`, `MenuNames.Dashboard` / `fxSVG.DataPie`, and the `StatusShort/Long` strings are now marked as project-owned.

Checked and consistent across the three skills: `Set` vs `UpdateContext`; validation `Key` (`fxEnum.<Thing>Fields`); modal Confirm / Leave / Cancel; spinner; badge (10 fill / 200 text, height); status colours; `ComponentWidth` / `ComponentHeight`; `Control:` wording; breakpoints (only in `pp-canvas`); the component-building threshold (three on one screen, or two screens).

---

## Needs a decision

1. **Scale of a component's default `AppTheme`.** The template and contract defaults are literals at Phone-layout scale (BodyXS 20, `'3XL'` 32 = Tablet base × 2). The text now says so. *Options:* (a) keep them; (b) change them to Tablet base values (BodyXS 10, `'3XL'` 16) to match `fxDesignScale = 1`. *Production:* the libraries use the Phone-layout values (BodyXS 20, `'3XL'` 32). The brief asked for the sentence "defaults are Tablet-layout base values". That would be false with the current numbers, so the sentence was written to match the numbers instead.
2. **Icon and fixed-size tokens.** Screens size icons with `fxTheme.Spacing.'3XL'`. The component template's `ComponentStyle.Icon.Size` default is a literal 32, which is twice the screen icon in a Tablet-layout app, and the button width is a literal 160. *Options:* (a) make component defaults `Self.AppTheme.Spacing.'3XL'` so they scale; (b) add size tokens (`fxTheme.Size.Icon…` or `fxAppDefaults.Layout.IconSize`) to the theme and the defaults; (c) keep literals. *Production:* icons are literal `Width: =32` with `Height: =Self.Width`; spacing tokens are used for padding only.
3. **The 44px tap-target constant.** It is written inline as `44 * fxDesignScale`, but `pp-canvas` says no magic numbers in a screen. *Options:* (a) keep it inline (it is Microsoft's number); (b) add `fxAppDefaults.Layout.MinTapTarget: 44 * fxDesignScale`. *Production:* mixed. Tappable images are 48 and 68, but some tappable icons are 32 and buttons 40.
4. **Default layout for new apps.** `fxDesignScale` supports both Tablet and Phone layouts. *Options:* (a) recommend Tablet for new apps, as Microsoft does for responsive apps; (b) recommend Phone; (c) leave it per project. *Production:* Phone-layout apps (doubled coordinates).
5. **`Confirm()` vs `cmp_Modal`.** We chose `cmp_Modal` and listed the difference in "Where we differ". Confirm that the team keeps this, since Microsoft now steers agents to `Confirm()`. *Production:* modal components.
6. **`CollectingReadOnlyTable` on `colUserRoles`.** We accept the warning because a named formula cannot call a flow. Confirm that, or move roles to a data source a named formula can read. *Production:* collected from a flow on the splash.

## Verify live (Studio only)

- Save the test app in Studio. Changes pushed by every round so far are unsaved. Then `sync_canvas` and diff.
- `fxDesignScale`: in a Tablet-layout and a Phone-layout app, the `HS_lbl_ScreenSize` check classifies laptop, tablet and phone correctly.
- SVG text renders (font with quotes stripped) in charts and progress bars at runtime, not just at compile.
- `fxSpinnerImage` animates in an Image control on the web and mobile players, and `cmp_LoadingSpinner` really has a `SpinnerImage` input (`describe_control`). The test app had no component library, so no library property name has been confirmed live.
- A padded Image (`PaddingTop` etc.) draws the icon at `'3XL'` inside a `44 * fxDesignScale` tap area, and the accessibility checker passes.
- The HTML text px-to-pt factor (0.75) matches modern text size. The badge measuring trick works inside a sealed component.
- The unsaved-work guard: `Select(XX_btn_Leave)` runs after the modal closes; Stay keeps the input.
- `get_appchecker_errors` and `get_accessibility_errors` on the starter templates and on the visuals r3 scenario output. r3 had no session.
- The component default `AppTheme` renders in the library editor.

## Known unfixed issues

- None of the three skills was re-tested after its final fixes (pp-canvas r3, components r2, visuals r3). Run one more round on this branch.
- `evals/` does not exist. CONTRIBUTING requires an eval per rule; there are none for the canvas skills yet.
- Decisions 1–3 above leave a real scaling gap: in a Tablet-layout app, a component's literal icon size of 32 is twice the size of screen icons.
- The status-to-colour map (`fxStatusStyles`) in `theme.md` has a `Border` (step 50), while the visuals badge uses `BorderColor: =Self.Fill`. Both work, but the 50 step is unused for badges.

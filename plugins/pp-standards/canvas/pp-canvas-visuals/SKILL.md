---
name: pp-canvas-visuals
description: Charts, graphs, icons, SVG images, progress bars, badges, gauges and other custom visuals in Power Apps canvas apps - our team's standard for going beyond stock controls with generated SVG in an Image control and CSS in an HTML text control. Use when a canvas app needs a chart (pie, donut, grouped or stacked bar), an SVG icon or recoloured icon, a progress bar, status badge, separator or gradient, a loading spinner, an HtmlViewer trick, or when "there is no control for this". Used alongside Microsoft's canvas-apps skills and together with our core pp-canvas skill.
---

# Canvas visuals (our team)

Microsoft's canvas-apps skills say **what is possible and how to build it**. This skill says **how our team builds visuals that no stock control gives us the way we want**: icons, charts, progress bars, badges, separators and spinners, generated as SVG or HTML from Power Fx and coloured from the app theme. Apply both. If Microsoft's canvas-apps skill and ours disagree, ours wins — see "Where we differ" below.

Also apply the core `pp-canvas` skill for naming, error handling and app structure, and `pp-canvas-components` for the component contract and `fxTheme` tokens. Those rules are not repeated here.

When editing an existing app, keep its existing visuals and names unless asked to change them; apply these rules to everything you add. If the project has `docs/project-conventions.md` (an adopted project), read it first: where it differs from this skill, the project's way wins, also for what you add; this skill fills only what it doesn't cover.

## Where the visual lives

Decide this first. It depends on how often the visual is used, not on how complex it is.

| Used… | Build it as | Colours, icons and data come from |
|---|---|---|
| **Once**, on one screen | On that screen, built at the lowest rung that works (containers, Image + SVG, or HTML text): `RD_img_Progress` | App formulas directly: `fnColorToHex(fxTheme.Colors.Success100)`, `fnOverrideSVGColor(fxSVG.Check, …)`, the screen's collections |
| **Three times on one screen, or on two or more screens** of the same app | A component in the app: `cmp_StatusBadge` | **Parameters only** (components stay sealed): `AppTheme: =fxTheme`, `ComponentStyle`, `IsMobileLayout`, data inputs, icons passed in already recoloured. Inside, colours come from `cmp_<Name>.AppTheme` (`Self.AppTheme` in property defaults), converted with `Mid(JSON(<colour>), 2, 7)` |
| **In more than one app** | A component in the component library: `cmp_Stepper` | Same parameters as an app component, plus the full contract (real descriptions, defaults, an `EmptyText` input) |

- Never paste the same SVG formula onto several screens; the second copy is the signal to make a component.
- Exception: a visual repeated in gallery or form rows can't be a component (components can't be placed there; see `pp-canvas-components`). Build it in the gallery template, with its colours from one map in `App.Formulas` (for a status: `fxStatusStyles`, `pp-canvas-components` → `references/theme.md`).
- The icon set always lives in `fxSVG` at app level. Screens use it directly; components receive the icon as a parameter.
- The component contract (inputs, outputs, events, naming) is in `pp-canvas-components`.
- Exception: dashboard charts are always our chart components, even when used once. They are app components, copied from another of our apps or built in each app that needs them (see [references/charts.md](references/charts.md)), not taken from the component library.

## Must-follow rules

### All generated graphics
- **MUST** No hard-coded colours inside SVG or HTML. Every colour is an `fxTheme` token turned into hex with `fnColorToHex` (inside a component: `Mid(JSON(<colour>), 2, 7)`).
- **MUST** Build every SVG image as `"data:image/svg+xml;utf8," & EncodeUrl(<svg>)`.
- Write attribute values inside SVG and HTML with single quotes.
- Size the `viewBox` of a chart, progress bar or gauge to the control's own `Width` and `Height`, so one SVG unit is one pixel. Icons and the spinner keep their source `viewBox` and scale with the control.
- Derive geometry in nested `With()` blocks, one layer per dependency, with short commented names.
- Every chart, progress bar and gauge has an empty state.
- Charts, progress bars and gauges are Image controls, so Microsoft's accessible-label check applies (`references/QAChecks.md`, Check 18): the label states the values the image shows. They are not interactive, so set `TabIndex: =-1` ([Microsoft Learn: accessible canvas apps](https://learn.microsoft.com/power-apps/maker/canvas-apps/accessible-apps#keyboard)). Studio's accessibility checker flags this; we accept it (see "Where we differ").

### Icons — [references/svg-icons.md](references/svg-icons.md)
- Icons live in `fxSVG` in `App.Formulas`, one member per icon, named for meaning (`Search`, `Save`), never for colour.
- **MUST** Recolour at the point of use: `fnOverrideSVGColor(fxSVG.Save, fxTheme.Colors.Primary100)`. No colour-variant members.
- One icon set per app, from the design (default: Fluent UI System Icons, 20px regular, `viewBox='0 0 20 20'`), with a single placeholder fill. For the default set, first check `fxSVG` (the starter has `Home`, `Help`, `Dismiss`), then get and convert missing icons with `scripts/fluent_icon.py` in this skill's folder: `python <skill folder>/scripts/fluent_icon.py "<icon name>"`.
- Choosing an icon (the set, finding it by meaning, what to do when none fits) is in `${CLAUDE_PLUGIN_ROOT}/reference/icons.md`. When the request shows an icon only as a picture (a screenshot or mock-up) and no `fxSVG` member clearly matches, don't pick one silently: name the closest Fluent icons (or the existing member you'd reuse) and ask which one.
- Component icon inputs accept a built-in icon name, an SVG data URI or an app image; the caller recolours. The component's default icon is a recognisable icon in a neutral fill, never a plain shape.
- Icon images are square (`Height: =Self.Width`). On screens they are the design's icon size, default 16 × `fxDesignScale`, read from the spacing token that holds it (`'3XL'` in the example scale); inside a component, the `ComponentStyle.Icon.Size` field (default: that token from `Self.AppTheme`), read with `Coalesce` as in the component template.
- An icon the user taps keeps its drawing at that size but sits in a tap area of at least `44 * fxDesignScale` in each dimension (Microsoft's `references/LayoutPolicies.md`, "TouchTarget44"), with `TabIndex: =0` and an `AccessibleLabel`. Decorative icons have `TabIndex: =-1` and `AccessibleLabel: =""`; the accessibility checker flags them and we accept it.

### Charts — [references/charts.md](references/charts.md)
- Dashboard charts are our SVG chart components: `cmp_PieChart` (pie and donut), `cmp_GroupedBarChart`, `cmp_StackedBarChart`. Use one even for a single chart. They are not in the component library: copy them from another of our apps by default, and build them from the chart reference and the `pp-canvas-components` component template only when none exists.
- One component per chart type; variants (axis range, donut, labels) are inputs, never copied components.
- Data in through table inputs (`ChartData`, `Labels`, `SeriesConfig`); the screen prepares data and passes series colours from `fxTheme`. `Table` input defaults are literal rows; theme colours fill blanks inside the drawing formula.
- **MUST** Chart instances set every input they rely on (`ShowLegend`, `ShowLabels` …) and `LayoutMinWidth: =0`, `LayoutMinHeight: =0`; otherwise the inputs are blank and the instance keeps a 640 × 640 minimum.
- Chart chrome (background, text, grid) comes from the component's `AppTheme`, not a `"Light"`/`"Dark"` switch with literal hex.
- Scale axis, label, legend and value text from a base size with `Min(vbW / BaseW, vbH / BaseH)` (base and chart geometry in theme units) and floor every text size. Size by role, not by token name: the title is the design's section-heading size and the subtitle its caption size, both unscaled; labels and legend start from the smallest size, floored at the smallest size × 0.75.
- Numbers in chart text use a fixed format with the project's locale tag (default `en-US`): `Text(v, "[$-en-US]#,##0")`.
- Bars: grouped bars share the slot width; stacked bars are wider; `TopPad` leaves room for the top axis value; `EnableRoundedBars` rounds only the top corners, with a path.
- Empty data draws "No data" or an empty ring with a zero legend — never a blank box.

### Progress bars, badges, separators, spinners and HTML text — [references/generated-graphics.md](references/generated-graphics.md)
- Progress bars for values in tables and dashboards are an SVG track plus a clamped fill (`frac` between 0 and 1); ends and label position per the design (default: rounded ends, label above).
- Progress through the steps of a form or wizard is a stepper, not an SVG bar: the library's `cmp_Stepper` in a library project (see `pp-canvas-components`), otherwise the project's stepper. If the project has neither, build the stepper to the design, or ask for it; never an SVG bar. Tell the user you used a stepper instead of the bar they asked for, and why.
- Do not show 100% until the work is actually complete.
- Status badges are a container and label, shaped per the design (default pill, radius `Height / 2`), with the hue's light tint as fill and, as text, the darkest step of the same hue the design gives; the pair must reach 4.5:1 contrast, otherwise ask the design owner.
- Gradient separators and gradient borders are an HTML text control; plain dividers are a rectangle with a theme fill.
- The loading spinner is one animated SVG named formula, `fxSpinnerImage`, coloured from the theme. Screens pass it to the overlay component; the splash shows it directly.
- **MUST** HTML text control `Size` is a theme size times `fxTheme.Other.PxToPtConversionFactor`.
- Need the rendered width of text? Measure it with a transparent HTML text control outside the layout flow; never guess from character count.
- Replay an SVG animation by changing a comment in the SVG (`"<!--r" & ctxProgressReplay & "-->"`).

## When there is no control for it

Climb one rung at a time and stop at the first that works. Rung 4 is the most code; do not reach for it because rung 3 took some thought.

| Rung | Use | Typical result |
|---|---|---|
| 1 | A stock control that does the job **and** takes our theme | buttons, inputs, galleries, containers |
| 2 | A component we already have: a library component (see `pp-canvas-components`) or our chart components above | modal, dropdown, tabs, stepper, spinner, charts |
| 3 | A composition of containers and labels | card, stat tile, label-value row, status badge |
| 4 | SVG generated in Power Fx, shown in an Image control | icon, chart, progress bar, gauge, spinner |
| 5 | An HTML text control | gradient line, gradient border, mixed-colour inline text, rich text, text measuring |
| 6 | A code component (PCF) | real per-element interaction: drag, hit testing, tooltips — agree with the team first |

- An SVG is one image: no per-element clicks or tooltips. If each element must be clickable, it is rung 3 or rung 6.
- Before inventing an approach at rung 4, read the matching reference file; the geometry for pies, bars and progress bars is already solved.
- If none of these rules covers the case, say so and ask, rather than inventing a team rule.

## Where to read more

| When you are… | Read |
|---|---|
| Adding, colouring or sizing an icon; editing `fxSVG`; giving a component an icon input | [references/svg-icons.md](references/svg-icons.md) |
| Building, changing or placing a pie, donut, grouped bar or stacked bar chart, a legend or a chart empty state | [references/charts.md](references/charts.md) |
| Building a progress bar, badge, separator, gradient, spinner or animation; using an HTML text control; measuring text width; choosing HTML text vs Image + SVG | [references/generated-graphics.md](references/generated-graphics.md) |

## Where we differ from Microsoft's canvas-app skill

| Microsoft's canvas-apps skill says | Our rule |
|---|---|
| High-level controls are "easy to miss and expensive to reinvent with primitives"; charts are styled with `ItemColorSet` (`references/ControlGuide.md`) | Dashboard charts use our SVG chart components so every chart shares the theme, legend layout and empty state; the screen passes series colours from `fxTheme` |
| Status badges use `ModernBadge` with `ThemeColor: =BadgeColor.Success` (`references/ControlGuide.md`); building a badge from primitives without checking the control inventory is listed as an anti-pattern (`references/DesignGuide.md`) | Status badges are a container and label (shape per the design) coloured from our `fxTheme` status tokens, so they match the rest of the app |
| Progress is a `ModernProgressBar` (`BasePaletteColor`, `FillColor`, `TrackColor`, and shape and thickness enums), and building one from primitives without checking the control inventory is an anti-pattern (`references/ControlGuide.md`, `references/DesignGuide.md`) | Progress bars for values in tables and dashboards are SVG with a theme-coloured track and fill, so they follow the theme, keep their label and shape at any row height, show completion and can replay their animation. Wizard progress is a stepper (`cmp_Stepper` in a library project) |
| Size a badge or status pill with `FillPortions: =0` and a fixed `Width` (or `LayoutMinWidth`) that fits the longest value it can display (`references/LayoutGuide.md`, "Give labelled controls room for their longest value") | Status badges hug their text: the width is measured with a transparent HTML text control (`references/generated-graphics.md`, *Measure text width*), so short values leave no gap and long ones never clip |
| Purely decorative controls are not labelled (`references/QAChecks.md`, Check 18 exception); the accessibility checker (`get_accessibility_errors` in the canvas tools; `check_accessibility` in Microsoft's canvas-app skill) still reports them | We keep `TabIndex: =-1` on charts, progress bars and gauges, `TabIndex: =-1` with `AccessibleLabel: =""` on decorative images, icons and rectangles, `TabIndex: =-1` on a modal's tap-to-close overlay (keyboard users close the modal with its X), and `TabIndex: =-1` on a spinner image (labelled `fxAppDefaults.Strings.Loading`). The checker reports `TabIndexShouldBeDefinedForInteractiveControl` and `AccessibleLabelNeeded` on these; we accept those results and do not count them as failures. Every other checker result is fixed |

When you hand a visual to Microsoft's builder agents, tell them which of our components or which reference file to follow, and give colours as `fxTheme` tokens.

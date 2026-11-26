---
name: pp-canvas-visuals
description: Charts, graphs, icons, SVG images, progress bars, badges, gauges and other custom visuals in Power Apps canvas apps - our team's standard for going beyond stock controls with generated SVG in an Image control and CSS in an HTML text control. Use when a canvas app needs a chart (pie, donut, grouped or stacked bar), an SVG icon or recoloured icon, a progress bar, status badge, separator or gradient, a loading spinner, an HtmlViewer trick, or when "there is no control for this". Used alongside Microsoft's canvas-apps skills and together with our core pp-canvas skill.
---

# Canvas visuals (our team)

Microsoft's canvas-apps skills say **what is possible and how to build it**. This skill says **how our team builds visuals that no stock control gives us the way we want**: icons, charts, progress bars, badges, separators and spinners, generated as SVG or HTML from Power Fx and coloured from the app theme. Apply both. If Microsoft's canvas-apps skill and ours disagree, ours wins — see "Where we differ" below.

Also apply the core `pp-canvas` skill for naming, error handling and app structure, and `pp-canvas-components` for the component contract and `fxTheme` tokens. Those rules are not repeated here.

When editing an existing app, keep its existing visuals and names unless asked to change them; apply these rules to everything you add.

## Where the visual lives

Decide this first. It depends on how often the visual is used, not on how complex it is.

| Used… | Build it as | Colours, icons and data come from |
|---|---|---|
| **Once**, on one screen | An Image (SVG) or HTML text control on that screen: `RD_img_Progress` | App formulas directly: `fnColorToHex(fxTheme.Colors.Success100)`, `fnOverrideSVGColor(fxSVG.Check, …)`, the screen's collections |
| **Three times on one screen, or on two or more screens** of the same app | A component in the app: `cmp_StatusBadge` | **Parameters only** (components stay sealed): `AppTheme: =fxTheme`, `ComponentStyle`, `IsMobileLayout`, data inputs, icons passed in already recoloured. Inside, colours come from `Self.AppTheme`, converted with `Mid(JSON(<colour>), 2, 7)` |
| **In more than one app** | A component in the component library: `cmp_PieChart` | Same parameters as an app component, plus the full contract (real descriptions, defaults, an `EmptyText` input) |

- Never paste the same SVG formula onto several screens; the second copy is the signal to make a component.
- The icon set always lives in `fxSVG` at app level. Screens use it directly; components receive the icon as a parameter.
- The component contract (inputs, outputs, events, naming) is in `pp-canvas-components`.

## Must-follow rules

### All generated graphics
- **MUST** No hard-coded colours inside SVG or HTML. Every colour is an `fxTheme` token turned into hex with `fnColorToHex` (inside a component: `Mid(JSON(<colour>), 2, 7)`).
- **MUST** Build every SVG image as `"data:image/svg+xml;utf8," & EncodeUrl(<svg>)`.
- Write attribute values inside SVG and HTML with single quotes.
- Size the SVG `viewBox` to the control's own `Width` and `Height`, so one SVG unit is one pixel.
- Derive geometry in nested `With()` blocks, one layer per dependency, with short commented names.
- Every chart, progress bar and gauge has an empty state.

### Icons — [references/svg-icons.md](references/svg-icons.md)
- Icons live in `fxSVG` in `App.Formulas`, one member per icon, named for meaning (`Search`, `Save`), never for colour.
- **MUST** Recolour at the point of use: `fnOverrideSVGColor(fxSVG.Save, fxTheme.Colors.Primary100)`. No colour-variant members.
- One icon set (Fluent UI System Icons, 20px regular, `viewBox='0 0 20 20'`) with a single placeholder fill. Get and convert icons with `scripts/fluent_icon.py` in this skill's folder: `python <skill folder>/scripts/fluent_icon.py "<icon name>"`.
- Component icon inputs accept a built-in icon name, an SVG data URI or an app image; the caller recolours.
- Icon images are square (`Height: =Self.Width`) and sized from a theme or component size input.

### Charts — [references/charts.md](references/charts.md)
- Dashboard charts are our SVG chart components: `cmp_PieChart` (pie and donut), `cmp_GroupedBarChart`, `cmp_StackedBarChart`.
- One component per chart type; variants (axis range, donut, labels) are inputs, never copied components.
- Data in through table inputs (`ChartData`, `Labels`, `SeriesConfig`); the screen prepares data and passes series colours from `fxTheme`.
- Chart chrome (background, text, grid) comes from the component's `AppTheme`, not a `"Light"`/`"Dark"` switch with literal hex.
- Scale from a base size with `Min(vbW / BaseW, vbH / BaseH)` and floor every text size.
- Empty data draws "No data" or an empty ring with a zero legend — never a blank box.

### Progress bars, badges, separators, spinners and HTML text — [references/generated-graphics.md](references/generated-graphics.md)
- Progress bars are an SVG track plus a clamped fill (`frac` between 0 and 1) with rounded ends, label above.
- Do not show 100% until the work is actually complete.
- Status badges are a pill container (radius `Height / 2`) with the status step 10 as fill and step 200 of the same hue as text.
- Gradient separators and gradient borders are an HTML text control; plain dividers are a rectangle with a theme fill.
- The loading spinner is an animated SVG coloured from the theme, inside the overlay component.
- **MUST** HTML text control `Size` is a theme size times `fxTheme.Other.PxToPtConversionFactor`.
- Need the rendered width of text? Measure it with a hidden HTML text control; never guess from character count.
- Replay an SVG animation by changing a comment in the SVG (`"<!--r" & ctxProgressReplay & "-->"`).

## When there is no control for it

Climb one rung at a time and stop at the first that works. Rung 4 is the most code; do not reach for it because rung 3 took some thought.

| Rung | Use | Typical result |
|---|---|---|
| 1 | A stock control that does the job **and** takes our theme | buttons, inputs, galleries, containers |
| 2 | A component we already have (see `pp-canvas-components`, and the chart components above) | modal, dropdown, tabs, spinner, charts |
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
| Status badges use `ModernBadge` with `ThemeColor: =BadgeColor.Success` (`references/ControlGuide.md`) | Status badges are a pill container coloured from our `fxTheme` status tokens, so they match the rest of the app |
| Progress is a `ModernProgressBar` styled through its own colour enums (`references/ControlGuide.md`) | Progress bars in tables and dashboards are SVG with a theme-coloured track and fill and a label |

When you hand a visual to Microsoft's builder agents, tell them which of our components or which reference file to follow, and give colours as `fxTheme` tokens.

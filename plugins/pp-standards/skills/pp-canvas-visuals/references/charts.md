# Charts

How our team builds pie, donut, grouped bar and stacked bar charts: a component that turns a table into SVG in one Image control.

Token names are the example vocabulary (`pp-canvas-components` → `references/theme.md`); use the project's own, and add a step the project's theme lacks to `fxTheme` first, from the design system.

## Contents
- [The chart components](#the-chart-components)
- [Inputs: data in, colours in](#inputs-data-in-colours-in)
- [Building the SVG](#building-the-svg) (incl. the accessible label)
- [Pie and donut geometry](#pie-and-donut-geometry)
- [Bar geometry and axes](#bar-geometry-and-axes)
- [Legends and text](#legends-and-text)
- [Empty states](#empty-states)
- [Animation](#animation)
- [Placing a chart on a screen](#placing-a-chart-on-a-screen)

---

## The chart components

### Dashboard charts are our SVG chart components
Every chart in an app then shares the theme, fonts, legend layout and empty state, and a fix lands in every chart at once.

The chart components are app components, not part of the component library. By default, copy the team's existing chart component (from the library project or another of our apps) and adapt it; build it from this file and `pp-canvas-components` → `templates/cmp_Component.pa.yaml` only when none exists. This file gives the rules and the geometry as bullet points, not a full `cmp_PieChart` image formula. Keep these names.

Every token the chart reads (the neutrals it uses, each palette colour, any status `100` step) must be in the component's default `AppTheme`, so the component compiles on its own; the template's default lacks most of them.

| Component | Draws | Data shape |
|---|---|---|
| `cmp_PieChart` | pie, or donut with `DonutMode` | one row per slice |
| `cmp_GroupedBarChart` | bars side by side per category | one row per category and series |
| `cmp_StackedBarChart` | bars stacked per category | one row per category and series |

Good: `AD_cmp_StatusDonut` (instance of `cmp_PieChart`)

Bad: a stock chart control on one dashboard and an SVG chart on the next; `cmpStatusChart` (no underscore)

### One component per chart type; variants are inputs
Copied components drift: a fix made in one copy never reaches the other. A fixed 0–100 axis, a donut hole, value labels or a different bar shape are inputs on the same component.

Good:
```powerfx
AD_cmp_CompletionBars.YAxisMax: =100          // percentage chart
AD_cmp_VolumeBars.YAxisMax:     =Blank()      // blank = round up from the data
```

Bad:
```powerfx
// cmp_GroupedBarChart and cmp_BarChartCopy, identical except yMax: 100
```

---

## Inputs: data in, colours in

### Charts take data through table inputs and never read a data source
The screen owns the query and the filters; the component only draws. The same component then works for any table.

| Input | Type | Used by | Shape / meaning |
|---|---|---|---|
| `ChartData` | Table | all | pie: `{Label, Value, Color}`; bar: `{Label, Series, Value}` |
| `Labels` | Table | bars | `{Label}` — category order on the x axis |
| `SeriesConfig` | Table | bars | `{Series, Color}` — series order and colour; a blank `Color` takes the theme palette. Default: literal rows, e.g. `Table({Series: "Series 1", Color: ""})` |
| `DefaultColors` | Table | pie | `{Color}` hex text — used, in order, for rows with no `Color`. Default `Table({Color: ""})`: blank takes the theme palette. An instance that omits it passes an empty table, so the drawing formula checks `CountRows` before cycling through it (see [Pie and donut geometry](#pie-and-donut-geometry)) |
| `ChartTitle`, `ChartSubtitle` | Text | all | blank hides the line |
| `EmptyText` | Text | all | shown when there is no data |
| `ShowTitle` | Boolean | all | draws the title and subtitle lines |
| `ShowLegend` | Boolean | all | pie: one row per slice under the chart (swatch, label, value); bars: one row of swatch and series name, top right |
| `ShowLabels` | Boolean | pie | the slice's percentage on each slice; no label on a 0% slice |
| `ShowPercentages` | Boolean | pie | adds each slice's percentage after its value in the legend |
| `ShowValues` | Boolean | bars | grouped: each bar's value above it; stacked: each stack's total above it, none when the total is 0 |
| `ShowGrid` | Boolean | bars | gridlines at each axis step; the axis values show either way |
| `EnableRoundedBars` | Boolean | bars | `true` (default) rounds the top corners of each bar, or of the top segment of a stack; `false` draws square bars |
| `DonutMode`, `DonutThickness`, `ShowEmptyRing` | Boolean / Number | pie | thickness is a share of the radius (0.3–0.9) |
| `YAxisMax` | Number | bars | blank = next multiple of 5 above the largest value |
| `Animate`, `AnimationDuration` | Boolean / Number | all | seconds |
| `AppTheme`, `ComponentStyle` | Record | all | as every component (see `pp-canvas-components`) |

`Show*` inputs each show or hide one part of the chart (`pp-canvas-components` allows `Show*` for exactly that). Every instance sets the ones it relies on: an omitted input is blank, so `false`, not its default (`pp-canvas-components` → `using-a-component.md`, *Consuming a component*).

### `Table` input defaults are literal; theme colours are applied in the drawing formula
A `Table` default that reads `Self.AppTheme` gets a sample schema, and a screen that passes a real `SeriesConfig` or `DefaultColors` then fails to compile. Default to literal rows with a blank `Color`, and fill blanks from a palette built from `AppTheme` inside the image formula.

Good:
```powerfx
// DefaultColors default
=Table({Color: ""})
// in an outer With layer of the image formula: the project's categorical tokens, in the design's order
// (the names below are placeholders from the example vocabulary)
palette: Table(
    {Color: Mid(JSON(cmp_PieChart.AppTheme.Colors.Teal100), 2, 7)},
    {Color: Mid(JSON(cmp_PieChart.AppTheme.Colors.Rose100), 2, 7)},
    {Color: Mid(JSON(cmp_PieChart.AppTheme.Colors.Primary100), 2, 7)},
    {Color: Mid(JSON(cmp_PieChart.AppTheme.Colors.Secondary100), 2, 7)}
),
```

Bad:
```powerfx
// DefaultColors default: compiles only until a screen passes its own table
=Table({Color: Mid(JSON(Self.AppTheme.Colors.Teal100), 2, 7)}, {Color: Mid(JSON(Self.AppTheme.Colors.Rose100), 2, 7)})
```

### **MUST** Series and slice colours are passed in as hex from `fxTheme`
SVG needs hex text; converting a theme token at the call site keeps the token as the single owner of the colour.

Good:
```powerfx
// fxAppDefaults.Strings.ChartLabels is the project's own group in App.Formulas: one label per category
ChartData: =Table(
    {Label: fxAppDefaults.Strings.ChartLabels.Submitted, Value: Sum(colRequestStats, Submitted), Color: fnColorToHex(fxTheme.Colors.Success100)},
    {Label: fxAppDefaults.Strings.ChartLabels.Draft,     Value: Sum(colRequestStats, Draft),     Color: fnColorToHex(fxTheme.Colors.Warning100)}
)
```

Bad:
```powerfx
ChartData: =Table({Label: fxAppDefaults.Strings.ChartLabels.Submitted, Value: 12, Color: "#2E7D32"}, …)
```

### A chart by status reads its colours from `fxStatusStyles`
Statuses map to colours once, in `fxStatusStyles` (`pp-canvas-components` → `references/theme.md`). A chart that picks its own token per status is a second home, and a badge and a donut on the same dashboard drift apart.

The map's `Fill` is the hue's pale tint and its `Text` the darkest step; neither suits a slice or bar. Add a `Chart` column to the project's map holding the hue's `100` step (in the example vocabulary), and read it by status.

The label comes from the same place: the status choice's display name (`Text(<status>)`), not a separate list of per-status strings, so adding a status means editing one map.

Good:
```powerfx
// fxStatusStyles row, with the chart step next to the badge colours
{Status: 'Status (Requests)'.Approved, Fill: fxTheme.Colors.Success10, Border: fxTheme.Colors.Success50, Text: fxTheme.Colors.Success200, Chart: fxTheme.Colors.Success100, BadgeStatus: "Success"}

// chart row
{Label: Text('Status (Requests)'.Approved), Value: …, Color: fnColorToHex(LookUp(fxStatusStyles, Status = 'Status (Requests)'.Approved).Chart)}
```

Bad:
```powerfx
// the status's label and colour chosen again in the chart
{Label: fxAppDefaults.Strings.ChartLabels.Approved, Value: …, Color: fnColorToHex(fxTheme.Colors.Success100)}
```

### **MUST** Chart chrome colours come from the component's `AppTheme`
Background, title, axis, grid and legend text follow the app theme like every other control. A `Theme: "Light"/"Dark"` input with literal hex inside the component is a second, unmanaged palette.

Good:
```powerfx
With(
    {
        BgColor:    Mid(JSON(Coalesce(cmp_PieChart.ComponentStyle.BackgroundColor, cmp_PieChart.AppTheme.Colors.Neutral00)), 2, 7),
        TitleColor: Mid(JSON(Coalesce(cmp_PieChart.ComponentStyle.TitleColor, cmp_PieChart.AppTheme.Colors.Neutral200)), 2, 7),
        SubColor:   Mid(JSON(Coalesce(cmp_PieChart.ComponentStyle.SubtitleColor, cmp_PieChart.AppTheme.Colors.Neutral120)), 2, 7),   // subtitle, legend values, empty text
        GridColor:  Mid(JSON(Coalesce(cmp_PieChart.ComponentStyle.GridColor, cmp_PieChart.AppTheme.Colors.Neutral20)), 2, 7),
        EmptyColor: Mid(JSON(Coalesce(cmp_PieChart.ComponentStyle.EmptyColor, cmp_PieChart.AppTheme.Colors.Neutral40)), 2, 7)    // empty ring only, never text
    },
    …
)
```

A chart's `ComponentStyle` has exactly these colour fields: `BackgroundColor`, `TitleColor`, `SubtitleColor`, `GridColor`, `EmptyColor`. Its default derives each one from `Self.AppTheme` with the tokens above, and the chart reads each with `Coalesce(<component>.ComponentStyle.<field>, <token>)`, as every component does (see `pp-canvas-components`).

Bad:
```powerfx
BgColor:    If(cmp_PieChart.Theme = "Dark", "#2A2E35", "#FFFFFF"),
TitleColor: If(cmp_PieChart.Theme = "Dark", "#F3F4F6", "#1E2228")
```

---

## Building the SVG

### Compute geometry in nested `With()` layers, one layer per dependency
A `With` record cannot read its own fields, so each value that depends on another goes one layer deeper. Layers read top to bottom: inputs → scale → sizes → positions → SVG fragments → document. Name values briefly and comment the non-obvious ones.

Good:
```powerfx
="data:image/svg+xml;utf8," & EncodeUrl(
    With(
        // xs: the smallest size; base and geometry are in theme units
        {Data: cmp_PieChart.ChartData, vbW: Self.Width, vbH: Self.Height, xs: cmp_PieChart.AppTheme.Typography.Size.BodyXS},
        With(
            // BaseW 32 * xs, BaseH 41 * xs: 320 × 410 at the example Tablet BodyXS of 10
            {Scale: Min(vbW / (32 * xs), vbH / (41 * xs)), total: Sum(Data, Value), n: CountRows(Data)},
            With(
                {
                    // chart geometry, not spacing tokens; in theme units like the base
                    HPad: 2 * xs * Scale,
                    headerBottom: 7 * xs * Scale,                   // below title and subtitle
                    labelSize: Max(xs * Scale, xs * 0.75),
                    legendTextSize: Max(xs * Scale, xs * 0.75)
                },
                With(
                    // legend row pitch follows the legend text, so rows never touch
                    {rowH: legendTextSize * 1.6},
                    With(
                        // n legend rows plus one row of space between the pie and the legend
                        {legendH: If(cmp_PieChart.ShowLegend && n > 0, (n + 1) * rowH, 0)},
                        With(
                            // pie fills the height left after header and legend, capped by width
                            {radius: Max(Min((vbW - 2 * HPad) / 2, (vbH - headerBottom - legendH) / 2), xs)},
                            "<svg xmlns='http://www.w3.org/2000/svg' width='100%' height='100%' viewBox='0 0 " & vbW & " " & vbH & "' preserveAspectRatio='xMidYMin meet'>" &
                            slicePaths & legendSvg &
                            "</svg>"
                        )
                    )
                )
            )
        )
    )
)
```

Bad:
```powerfx
// one flat record whose fields reference each other, or the same expression repeated in every attribute
"<circle cx='" & Parent.Width / 2 & "' cy='" & (Parent.Height - 60) / 2 + 40 & "' r='" & Min(Parent.Width, Parent.Height - 60) / 2 - 20 & "'/>"
```

### The `viewBox` is the control's own size
`viewBox='0 0 " & vbW & " " & vbH & "'` with `vbW: Self.Width` and `vbH: Self.Height` (the Image control's own size) makes one SVG unit one pixel, so fonts and gaps mean the same as on other controls and the chart re-renders correctly when the container resizes.

### Scale theme sizes from a base size and floor every text size
`Scale: Min(vbW / BaseW, vbH / BaseH)` keeps proportions when the chart grows or shrinks; the floor keeps text readable on a phone. `BaseW`, `BaseH` and the chart geometry are in theme units (multiples of the smallest size, `32 * xs` × `41 * xs`), because a sealed component can't read `fxDesignScale`: a literal Tablet base would double the text in a Phone-layout app, where both the theme sizes and the `viewBox` are doubled. Sizes start from `AppTheme.Typography.Size` (the component's copy of `fxTheme.Typography`); inside SVG markup they are pixels and take no conversion factor.

Pick each size by its role and read the design's name for it; the names in the examples are the example vocabulary:

| Text | Size | Scaled |
|---|---|---|
| title | the design's section-heading size (`HeadingMD` in the examples) | no |
| subtitle | the design's caption size (`Caption` in the examples) | no |
| axis, label, legend and value text | the design's smallest size (`BodyXS`) | yes, floored at the smallest size × 0.75 |

Good:
```powerfx
// xs: cmp_PieChart.AppTheme.Typography.Size.BodyXS, the smallest size
labelSize:      Max(xs * Scale, xs * 0.75),
legendTextSize: Max(xs * Scale, xs * 0.75),
```

Bad:
```powerfx
labelSize: 13 * Scale          // literal size, and unreadable when the chart is small
BaseW: 320                     // literal Tablet base: text twice the theme size in a Phone-layout app
```

### Chart titles use the theme sizes, never scaled with the chart
Titles sit next to the screen's own headings and must match them whatever the chart's height. A title scaled with the chart gets bigger in a taller chart, and charts of different heights on one screen get different title sizes. Only axis, label, legend and value text scale.

Good:
```powerfx
titleSize: cmp_PieChart.AppTheme.Typography.Size.HeadingMD,   // section-heading size
subSize:   cmp_PieChart.AppTheme.Typography.Size.Caption,     // caption size
```

Bad:
```powerfx
titleSize: Max(cmp_PieChart.AppTheme.Typography.Size.HeadingMD * (vbH / 350), cmp_PieChart.AppTheme.Typography.Size.HeadingSM)
```

### Read a row by position with `Index(Data, i)` inside `ForAll(Sequence(n), …)`
Slices and bars need their position for angles, offsets and staggered animation; `Sequence` gives it and `Index` returns that row.

Good:
```powerfx
ForAll(Sequence(n), With({row: Index(Data, Value), idx: Value}, {i: idx, label: row.Label, value: row.Value}))
```

Bad:
```powerfx
ForAll(Data, …)      // no position, so no start angle or x offset
```

### The Image's accessible label is built inside the component
The label states what the chart shows (`SKILL.md`, *All generated graphics*): the title, then each label with its value in the same fixed number format as the chart text, or `EmptyText` when there is no data. The component builds it, so every instance gets it without the screen repeating the data.

Good:
```powerfx
// the Image inside cmp_PieChart
AccessibleLabel: =With({Data: cmp_PieChart.ChartData},
    If(IsEmpty(Data), cmp_PieChart.EmptyText,
        cmp_PieChart.ChartTitle & ": " & Concat(Data, Label & " " & Text(Value, "[$-en-US]#,##0"), ", ")))

// bars: one entry per category, its series values in SeriesConfig order
AccessibleLabel: =With({Data: cmp_GroupedBarChart.ChartData},
    If(IsEmpty(Data), cmp_GroupedBarChart.EmptyText,
        cmp_GroupedBarChart.ChartTitle & ": " & Concat(cmp_GroupedBarChart.Labels As tmpLbl,
            tmpLbl.Label & " (" & Concat(cmp_GroupedBarChart.SeriesConfig As tmpSer,
                tmpSer.Series & " " & Text(Coalesce(LookUp(Data, Label = tmpLbl.Label && Series = tmpSer.Series).Value, 0), "[$-en-US]#,##0"), ", ") & ")", "; ")))
```

Bad:
```powerfx
AccessibleLabel: ="Chart"       // says nothing about the values
```

---

## Pie and donut geometry

Build a `slices` table first, then `Concat` it into paths and legend rows.

```powerfx
slices: ForAll(
    Sequence(n),
    With(
        {row: Index(Data, Value), idx: Value},
        {
            i: idx,
            label: row.Label,
            value: row.Value,
            // row colour, then DefaultColors, then the theme palette (blank strings are skipped)
            color: Coalesce(
                row.Color,
                // an omitted DefaultColors is an empty table: Mod(…, 0) would error and the whole chart would vanish
                If(CountRows(cmp_PieChart.DefaultColors) > 0, Index(cmp_PieChart.DefaultColors, Mod(idx - 1, CountRows(cmp_PieChart.DefaultColors)) + 1).Color),
                Index(palette, Mod(idx - 1, CountRows(palette)) + 1).Color
            ),
            percent: If(total > 0, row.Value / total * 100, 0),
            // degrees, starting at 12 o'clock
            start: If(total > 0, Sum(FirstN(Data, idx - 1), Value) / total * 360 - 90, -90),
            sweep: If(total > 0, row.Value / total * 360, 0)
        }
    )
)
```

For each slice, with angles in radians (`deg * pi / 180`):

- Outer points: `x = cx + radius * Cos(a)`, `y = cy + radius * Sin(a)`; inner points use `innerR = radius * (1 - DonutThickness)`.
- Pie slice: `M cx cy L x1 y1 A r r 0 largeArc 1 x2 y2 Z`.
- Donut slice: `M x1 y1 A r r 0 largeArc 1 x2 y2 L ix2 iy2 A innerR innerR 0 largeArc 0 ix1 iy1 Z`.
- `largeArc` is `1` when `sweep > 180`.
- A slice of 360° cannot be drawn as an arc: when `sweep >= 359.9` draw a filled `<circle>` for a pie; for a donut, one `<circle>` at `r = (radius + innerR) / 2` with `fill='none'`, `stroke='<color>'` and `stroke-width = radius - innerR`, so the hole stays transparent on any card.
- Slice labels sit at `radius * 0.65` on a pie and mid-ring `(radius + innerR) / 2` on a donut, along the slice's middle angle; skip labels for 0%.
- Space legend rows from the legend text size (`rowH: legendTextSize * 1.6`), never from a fixed number: a fixed pitch smaller than the text makes rows touch.
- Give the pie the height left after header and legend, capped by width, and spread any unused height into the legend rows (at most 60% extra per row) so the card does not look empty.

---

## Bar geometry and axes

- Plot area: `pw = vbW - 2 * Pad`, `ph = vbH - TopPad - BottomPad`, baseline `bY = vbH - BottomPad`.
- `TopPad` leaves room for the top axis value, which is centred on the top gridline: `TopPad: headerH + legendH + Max(If(ShowValues, valueSize * 1.6, 0), axisSize * 0.8)`. With less (`headerH + legendH + valueSize * 0.6`), the top value overlaps the title when there is no legend.
- Category slot `gap = pw / nLbl`, centre `cx = Pad + (i - 0.5) * gap`.
- Grouped bars share the slot: `barW: Min(gap * If(nLbl <= 4, 0.3, If(nLbl <= 8, 0.26, 0.22)), gap * 0.8 / nSer)`, and the group is centred on `cx`: bar `j` starts at `cx - nSer * barW / 2 + (j - 1) * barW`.
- Stacked bars are one bar per slot, so they are wider: `barW: gap * If(nLbl <= 4, 0.55, If(nLbl <= 8, 0.5, 0.42))`, centred on `cx`.
- Value for a category and series: `Coalesce(LookUp(Data, Label = tmpLabel && Series = tmpSeries).Value, 0)` — a missing row is zero, not an error.
- Height `h = v * ph / yMax`, top `y = bY - h`. Stacked bars add the heights below: `y2 = bY - h1 - h2`.
- Category order comes from `Labels`, series order and colour from `SeriesConfig` — never from the order rows happen to arrive in.
- Round only the top corners, and on a stack only the topmost visible segment. `rx` on a `<rect>` rounds all four corners, so draw a path, with `r: If(EnableRoundedBars, Min(0.3 * xs * Scale, barW / 2, h), 0)`:

```powerfx
"<path d='M" & x & " " & bY & " V" & y + r & " Q" & x & " " & y & " " & x + r & " " & y &
" H" & x + barW - r & " Q" & x + barW & " " & y & " " & x + barW & " " & y + r & " V" & bY & " Z' fill='" & color & "'/>"
```
For a stacked segment, replace `bY` with the segment's own bottom.

### Axis maximum is the next multiple of 5 unless `YAxisMax` is set
Gridlines then land on whole numbers and the chart never has a bar touching the top.

Good:
```powerfx
yMax: Coalesce(cmp_GroupedBarChart.YAxisMax, RoundUp(Max(Max(Data, Value), 1) / 5, 0) * 5),
// one gridline per 5 units up to 25, otherwise 5 intervals
yInt: If(yMax <= 25, yMax / 5, 5)
```

Stacked bars scale from the largest stack total, not the largest single row, or the stacks run past the top of the plot:
```powerfx
yMax: Coalesce(cmp_StackedBarChart.YAxisMax, RoundUp(Max(Max(ForAll(cmp_StackedBarChart.Labels As tmpLbl, {Tot: Sum(Filter(Data, Label = tmpLbl.Label), Value)}), Tot), 1) / 5, 0) * 5),
```

Bad:
```powerfx
yMax: Max(Data, Value)       // 0 when empty (division by zero), odd gridline values
```

### Wrap long x-axis labels onto at most two lines, then truncate with "…"
Overlapping labels are unreadable. Estimate characters per line from the slot width (`gap * 0.9 / (axisTextSize * 0.62)`, the character-width estimate below), put the words that fit on the first `<tspan>`, the rest on a second `<tspan dy=…>`, and cut the second line with `…`.

---

## Legends and text

### Legend placement follows the design (default: pie legends under the chart, bar legends top-right)
Pie legend rows are swatch, label left, value right-aligned (`text-anchor='end'`). Bar legends are one row of swatch + series name, placed with `<g transform='translate(…)'>` at the right edge.

### Estimate text width as `Len(text) * fontSize * 0.62` inside SVG
SVG cannot measure text before rendering; this estimate is good enough to place a legend from the right edge. Outside SVG, measure instead (see `generated-graphics.md`).

### Numbers in chart text use a fixed format
SVG text is built as a string, so the number format must be explicit. A fixed locale keeps thousands separators the same on every device; the locale tag is the project's (default `en-US`).

Good:
```powerfx
Text(row.Value, "[$-en-US]#,##0")
```

Bad:
```powerfx
"<text …>" & row.Value & "</text>"      // 1234 with no separator
```

### Every chart takes its font from the theme
`fnt: Substitute(cmp_PieChart.AppTheme.Typography.FontFamily & "", "'", "")` — set once in the outer `With` and used in every `<text>`. Never a literal font stack.

The font's text can contain single quotes (`'Segoe UI', …`), which would end the single-quoted `font-family` attribute and make the SVG invalid. Removing them is always safe: CSS reads `Segoe UI, Open Sans, sans-serif` the same way.

### Escape `&` and `<` in labels before they go into SVG
A label such as "R&D" makes the whole SVG invalid and the chart disappears.

Good:
```powerfx
label: Substitute(Substitute(row.Label, "&", "&amp;"), "<", "&lt;")
```

Bad:
```powerfx
"<text …>" & row.Label & "</text>"
```

---

## Empty states

### **MUST** Every chart draws something when there is no data
A blank card reads as a broken screen.

- No rows, or nothing to scale (`n < 1`, or `total <= 0` on a pie): draw the background and `EmptyText` centred, in `SubColor`. Text needs a contrast of at least 4.5:1 ([Microsoft Learn: accessible canvas apps](https://learn.microsoft.com/power-apps/maker/canvas-apps/accessible-apps#layout-and-color)); the pale `EmptyColor` is for the empty ring only.
- Pie with `ShowEmptyRing: true` and all values 0: draw the title, a ring in `EmptyColor` (`Neutral40`, with the donut hole), and the legend listing every label with 0. Use this when the categories matter even before data arrives (for example status counts).
- Keep `yMax` at least 5 so an all-zero bar chart still shows its axis.

Good:
```powerfx
If(
    n < 1 || (total <= 0 && !cmp_PieChart.ShowEmptyRing),
    // SubColor, fnt and titleSize come from the outer With layers
    "<svg …><text x='50%' y='50%' text-anchor='middle' dominant-baseline='middle' fill='" & SubColor & "' font-family='" & fnt & "' font-size='" & titleSize & "'>" & Substitute(Substitute(cmp_PieChart.EmptyText, "&", "&amp;"), "<", "&lt;") & "</text></svg>",
    …
)
```

Bad:
```powerfx
If(total = 0, "", …)       // empty image
```

---

## Animation

- `Animate` defaults to `true` (a default; the design may turn motion off); slices fade and scale in with a short per-slice delay (`(i - 1) * 0.08`s), bars grow from the baseline (`(i - 1) * 0.06`s).
- Put `@keyframes` in a `<style>` block inside the SVG only when `Animate` is on; bars may use SMIL `<animate attributeName='height' … fill='freeze'/>`.
- To replay after a filter change, see the replay rule in `generated-graphics.md`.

---

## Placing a chart on a screen

### The screen prepares chart data from collections it already loaded
The chart stays a pure function of its inputs, and the numbers on the chart match the numbers in the table next to it.

Good:
```powerfx
// fxAppDefaults.Strings.ChartLabels is the project's own group in App.Formulas
AD_cmp_StatusDonut.ChartData: =Table(
    {Label: fxAppDefaults.Strings.ChartLabels.Completed,   Value: ctxADCompleted,               Color: fnColorToHex(fxTheme.Colors.Success100)},
    {Label: fxAppDefaults.Strings.ChartLabels.Outstanding, Value: ctxADTotal - ctxADCompleted,  Color: fnColorToHex(fxTheme.Colors.Primary100)}
)

// grouped bar data: one row per category and series
AD_cmp_CategoryBars.ChartData: =Ungroup(
    ForAll(
        colCategoryStats As tmpCategory,
        Table(
            {Label: tmpCategory.Category, Series: fxAppDefaults.Strings.ChartLabels.AllRequests, Value: tmpCategory.Total},
            {Label: tmpCategory.Category, Series: fxAppDefaults.Strings.ChartLabels.Approved,    Value: tmpCategory.Approved}
        )
    ),
    Value
)
AD_cmp_CategoryBars.Labels:       =ForAll(colCategoryStats As tmpCategory, {Label: tmpCategory.Category})
AD_cmp_CategoryBars.SeriesConfig: =Table(
    {Series: fxAppDefaults.Strings.ChartLabels.Approved,    Color: fnColorToHex(fxTheme.Colors.Success100)},
    {Series: fxAppDefaults.Strings.ChartLabels.AllRequests, Color: fnColorToHex(fxTheme.Colors.Primary100)}
)
```

Bad:
```powerfx
AD_cmp_StatusDonut.ChartData: =Table({Label: fxAppDefaults.Strings.ChartLabels.Completed, Value: CountRows(Filter(Requests, Status = fxEnum.RequestStatuses.Completed))}, …)   // query inside the chart input
```

- Reading a loaded collection or variable in the chart input is fine; querying the data source there is not (Bad above).
- Do not copy data into a collection only to chart it: Microsoft advises reading read-only data natively rather than through a collection ([Microsoft Learn: optimize app load](https://learn.microsoft.com/power-apps/maker/canvas-apps/fast-app-page-load#load-data-fast)), and the app checker reports `CollectingReadOnlyTable` on a collection that is filled and never updated (as `pp-canvas` notes for `colUserRoles`). If the screen already shows the rows, derive the chart data from them in `ChartData`. Otherwise aggregate once in a named formula (for example `fxRequestStatusCounts`) that queries the source with delegable functions, and pass that formula. Never query inside the chart input.

### Size a chart from its container
The chart fills the card it sits in; its height is the card's height minus padding, its width the container's width minus padding. Never a literal pixel size.

A chart instance in an auto-layout container defaults to a 640 × 640 minimum (`describe_control`); release both, or a 300-high row draws the chart 640 high and clips it: the plot is cut off, and category labels and legend disappear.

Good:
```powerfx
Width:           =Parent.Width - Parent.PaddingLeft - Parent.PaddingRight
Height:          =Parent.Height - Parent.PaddingTop - Parent.PaddingBottom
LayoutMinWidth:  =0
LayoutMinHeight: =0
Fill:            =Color.Transparent
```

Bad:
```powerfx
Width:  =550
Height: =700
LayoutMinWidth: =0       // LayoutMinHeight left at 640
```

Reviewers see the chart component first on the Components tab, at its own default size and its default `AppTheme` (Phone-layout values). Check every chart there with its default inputs; if axis labels overlap, enlarge the component's own default `Width` and `Height` until they don't. Instances still size from their card.

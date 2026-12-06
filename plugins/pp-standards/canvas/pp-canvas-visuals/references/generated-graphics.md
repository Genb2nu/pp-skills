# Generated graphics and HTML text techniques

Progress bars, badges, separators, gradients, the loading spinner, animation replay, and the HTML text control tricks we rely on.

Token names are the example vocabulary (`pp-canvas-components` → `references/theme.md`); use the project's own, and add a step the project's theme lacks to `fxTheme` first, from the design system.

## Contents
- [HTML text control or Image + SVG?](#html-text-control-or-image--svg)
- [Progress bars](#progress-bars)
- [Replaying an animation](#replaying-an-animation)
- [Status badges](#status-badges)
- [Separators and gradients](#separators-and-gradients)
- [Loading spinner](#loading-spinner)
- [HTML text control techniques](#html-text-control-techniques)

---

## HTML text control or Image + SVG?

| Need | Use | Why |
|---|---|---|
| Shapes placed by numbers: bars, arcs, gauges, icons, spinners | Image + SVG | exact geometry, scales with the control, SVG animation |
| A colour gradient line, a gradient border round a card | HTML text control | one CSS rule (`linear-gradient`, `background-clip`) |
| Text with mixed colours inline (a red required `*`) | HTML text control | `<font color=…>` inside the text |
| Rich text from a data source | HTML text control | renders the stored markup |
| The rendered width of a piece of text | transparent HTML text control | see [measuring text width](#measure-text-width-with-a-transparent-html-text-control) |
| A card, tile, row or badge | containers and labels | stays native, reflows, no markup |

Do not lay out graphics as absolutely positioned `<div>`s in an HTML text control; that is a worse SVG.

---

## Progress bars

### A progress bar is an SVG with a label, a track and a clamped fill
Generated SVG gives a rounded, theme-coloured bar with its label at any row height. Clamping stops a bad count drawing past the track.

This is for values in tables and dashboards. Progress through the steps of a form or wizard is a stepper (the library's `cmp_Stepper` in a library project, see `pp-canvas-components`; otherwise the project's), not an SVG bar. If the project has neither, build the stepper to the design, or ask for it. When the user asked for a progress bar and you used a stepper, tell them, and why.

The clamp, the `viewBox` and the structure are the standard. The colour tokens, `barH`, the corner radius (`rx`) and the label position are `// DESIGN:` defaults: take them from the project's design.

Good:
```powerfx
// AD_img_Progress (Image in a gallery row)
="data:image/svg+xml;utf8," & EncodeUrl(
    With(
        {
            vbW: Self.Width,
            vbH: Self.Height,
            // DESIGN: track, label and fill tokens (defaults shown)
            TrackClr: fnColorToHex(fxTheme.Colors.Neutral20),
            LblClr:   fnColorToHex(fxTheme.Colors.Neutral120),
            FillClr:  fnColorToHex(If(ThisItem.IsComplete, fxTheme.Colors.Success100, fxTheme.Colors.Primary100)),
            frac:     Min(Max(ThisItem.Done / Max(ThisItem.Total, 1), 0), 1),
            fnt:       Substitute(fxTheme.Typography.FontFamily & "", "'", ""),   // no quotes inside the attribute: see charts.md
            labelSize: fxTheme.Typography.Size.BodyMD,   // pixels inside SVG markup: no factor
            barH: fxAppDefaults.Layout.ProgressBarHeight,   // DESIGN: the project's own Layout value, e.g. 16 * fxDesignScale
            gap:  fxTheme.Spacing.XL
        },
        With(
            // centre label + bar vertically
            {top: Max((vbH - (labelSize + gap + barH)) / 2, 0)},
            With(
                {
                    barY: top + labelSize + gap,
                    // never narrower than its own height, so the rounded ends stay round
                    w1: If(frac > 0, Max(vbW * frac, barH), 0),
                    LabelText: …                        // from frac: see "Do not show 100%" below
                },
                "<svg xmlns='http://www.w3.org/2000/svg' width='100%' height='100%' viewBox='0 0 " & vbW & " " & vbH & "'>" &
                "<text x='0' y='" & (top + labelSize) & "' fill='" & LblClr & "' font-family='" & fnt & "' font-size='" & labelSize & "' font-weight='600'>" & Substitute(Substitute(LabelText, "&", "&amp;"), "<", "&lt;") & "</text>" &
                "<rect x='0' y='" & barY & "' width='" & vbW & "' height='" & barH & "' rx='" & barH / 2 & "' fill='" & TrackClr & "'/>" &
                If(w1 > 0, "<rect x='0' y='" & barY & "' width='" & w1 & "' height='" & barH & "' rx='" & barH / 2 & "' fill='" & FillClr & "'/>", "") &
                "</svg>"
            )
        )
    )
)
// the label states the value; the image is not interactive
AccessibleLabel: =ThisItem.Title & " " & ThisItem.Done & " / " & ThisItem.Total
TabIndex:        =-1
```

Bad:
```powerfx
// two rectangles whose widths are recalculated by hand, colours as literals
AD_shp_Track.Fill: =RGBA(243, 242, 241, 1)
AD_shp_Fill.Width: =AD_shp_Track.Width * ThisItem.Done / ThisItem.Total     // divides by zero, overruns past 100%
```

- Width 0 draws nothing on the fill side; the track alone is the empty state.
- By default the fill colour switches to the success token when the item is complete, otherwise the primary token; the design may choose others.
- Compare rows against the same scale. For "share of the largest row" use `frac: ThisItem.Value / Max(Max(colStats, Value), 1)`.

### Do not show 100% until the work is actually complete
Rounding turns 199 of 200 into "100%", which tells the user they are done when they are not. A whole-number format rounds too (`Text(99.9, "[$-en-US]0")` is "100"), so round down first and cap unfinished work at 99.

Good:
```powerfx
// inside the inner With, where frac is in scope
LabelText: With(
    {tmpPct: RoundDown(frac * 100, 0)},
    Text(If(!ThisItem.IsComplete, Min(tmpPct, 99), tmpPct), "[$-en-US]0") & "%"   // fixed format with the project's locale tag, as in charts.md
)
```

Bad:
```powerfx
LabelText: Text(Round(frac * 100, 0)) & "%"
```

---

## Replaying an animation

### Replay an SVG animation by changing a comment inside the SVG
An image only re-renders, and so only replays its animation, when its text changes. A counter in an SVG comment changes the text without changing the drawing.

Good:
```powerfx
// on every filter or selection change
UpdateContext({ctxProgressReplay: ctxProgressReplay + 1});

// in the SVG, straight after the opening <svg> tag
"<!--r" & ctxProgressReplay & "--><style>@keyframes barGrow{from{width:0}}</style>" &
"<rect … style='animation:barGrow 0.8s cubic-bezier(0.4,0,0.2,1) both'/>"
```

Bad:
```powerfx
// no changing comment: the bars animate on first load and never again after a filter change
"<svg …><style>@keyframes barGrow{from{width:0}}</style>…"
```

Include the search text in the comment too (`& "|" & Substitute(AD_txt_Search.Value, "-", "_")`) when bars should replay as the user types; replace `-` because `--` is not allowed inside an SVG comment.

---

## Status badges

### A status badge is a container and label: the hue's light tint as fill, its darkest step as text
A container and a label stay native and accessible, and take their colours from our status tokens. The shape comes from the design (default: a pill, as below).

The text is the darkest step of the same hue the design gives (`200` in the example vocabulary), and it must reach 4.5:1 contrast on the fill. Check the pair; if no step of that hue reaches 4.5:1 on the fill, ask the design owner rather than picking a colour.

The example below uses the example vocabulary (`Success10` fill, `Success200` text).

Good:
```powerfx
// RD_conv_StatusBadge
Fill:         =If(ctxIsQuotaMet, fxTheme.Colors.Success10, fxTheme.Colors.Error10)
BorderColor:  =Self.Fill
Height:       =fxAppDefaults.Layout.BadgeHeight
RadiusTopLeft: =Self.Height / 2      // DESIGN: default pill; same for all four corners
PaddingLeft:  =fxTheme.Spacing.M
PaddingRight: =fxTheme.Spacing.M
Width:        =RD_htm_StatusBadgeWidthCalc.Height + Self.PaddingLeft + Self.PaddingRight

// RD_lbl_StatusBadge (ModernText)
Color: =If(ctxIsQuotaMet, fxTheme.Colors.Success200, fxTheme.Colors.Error200)
Align: =Align.Center
```

Bad:
```powerfx
Fill:  =RGBA(221, 239, 220, 1)
Width: =160                          // clips longer text, leaves gaps around short text
```

- Decide the status once (one boolean or one `fxEnum` value) and branch on that same value in `Fill` and `Color`; never compute the status twice.
- A badge repeated in gallery or form rows can't be a component (components can't be placed there; see `pp-canvas-components`). Build it in the gallery template, with its colours from one map in `App.Formulas` (for a status: `fxStatusStyles`, `pp-canvas-components` → `references/theme.md`).
- In a badge component (outside gallery and form rows), follow the enum rule in `pp-canvas-components`: a `Status` input set from the instance's own `Self.StatusTypes` output; when the status comes from data, set it from the `fxStatusStyles` map's `BadgeStatus` (`pp-canvas-components` → `references/theme.md`). `StatusTypes` has one member per status hue in the project's `fxTheme` (for example `Success`, `Warning`, `Error`, `Info`); add a missing hue to `fxTheme` from the design first. One `Switch` inside that maps it to the hue's tint for the fill and its darkest passing step for the text (`<Status>10` and `<Status>200` in the example vocabulary). Expose a `ComponentWidth` output (measured text width plus padding) next to `ComponentHeight`; instances bind `Width: =Self.ComponentWidth` and `Height: =Self.ComponentHeight`. Keep the measuring HTML text control outside the auto-layout pill, at the component root. A sealed component cannot read `fxAppDefaults.Layout.BadgeHeight`: the badge height is `ComponentStyle.Height`, default `Self.AppTheme.Typography.Size.Caption + Self.AppTheme.Spacing.S * 2`, and the side padding is `ComponentStyle.PaddingX`, default `Self.AppTheme.Spacing.M`.
- Size the badge to its text with the [measuring trick](#measure-text-width-with-a-transparent-html-text-control).

---

## Separators and gradients

### Plain dividers are a rectangle with a theme fill
Nothing more is needed, and it stays native.

Good:
```powerfx
RD_shp_Divider.Fill:   =fxTheme.Colors.Neutral40
RD_shp_Divider.Height: =fxAppDefaults.Layout.DividerHeight   // the project's own Layout value, e.g. 2 * fxDesignScale
```

Bad:
```powerfx
RD_shp_Divider.Fill: =RGBA(237, 235, 233, 1)
```

### Between gallery rows, number the rows and draw the divider at the top of each row, hidden on row 1
A divider at the bottom that hides on the last row needs `Last(gallery.AllItems)`, which a control cannot read inside its own gallery's template, and comparing a name breaks when two rows share it. An index column added once to `Items` gives every row its position.

Good:
```powerfx
// RD_galv_Items
Items: =With({tmpRows: Filter(colItems, IsActive)},
    ForAll(Sequence(CountRows(tmpRows)), Patch(Index(tmpRows, Value), {RowIndex: Value})))
// RD_shp_ItemDivider, at the top of the template
Y:       =0
Visible: =ThisItem.RowIndex <> 1
```

Bad:
```powerfx
// RD_shp_ItemDivider, at the bottom of the template
Visible: =ThisItem.ID <> Last(RD_galv_Items.AllItems).ID
```

### Gradient lines and gradient borders are an HTML text control with CSS
CSS draws a gradient in one rule. Colours are theme tokens converted to hex; append two hex digits for transparency (`& "99"`).

Good:
```powerfx
// DESIGN: tokens (Secondary* and Primary50 are not in the starter fxTheme)
// gradient separator under a header
RD_htm_HeaderGradient.HtmlText: =$"<div style='height:{fxTheme.Spacing.XS}px; width:{Self.Width}px; background:linear-gradient(90deg, {fnColorToHex(fxTheme.Colors.Primary100)} 5%, {fnColorToHex(fxTheme.Colors.Secondary100)} 100%)'></div>"

// gradient border round a card: the control sits behind the card's content, same size
RD_htm_CardBorder.HtmlText: =$"<div style='height:{Self.Height}px; width:{Self.Width}px; border-radius:{fxTheme.BorderRadius.L}px; border:{fxTheme.Other.BorderWidth * 2}px solid transparent;
    background-image:linear-gradient(90deg, {fnColorToHex(fxTheme.Colors.Primary10)}99 5%, {fnColorToHex(fxTheme.Colors.Secondary10)}99 100%),
                     linear-gradient(90deg, {fnColorToHex(fxTheme.Colors.Primary50)}99 5%, {fnColorToHex(fxTheme.Colors.Secondary50)}99 100%);
    background-origin:border-box; background-clip:padding-box, border-box;'></div>"
```

Bad:
```powerfx
RD_img_HeaderGradient.Image: ='gradient_line.png'        // fixed colours, blurs when stretched
background:linear-gradient(90deg, #1A5FB4 5%, #6A1B9A 100%)
```

Set all four paddings of these controls to 0 so the `<div>` fills the control exactly.

---

## Loading spinner

### The spinner is one animated SVG named formula, coloured from the theme, shown by the overlay component
An animated SVG needs no timer and no extra controls; the overlay component (see `pp-canvas-components`) handles the backdrop and blocking input. Every screen has an overlay, so the SVG lives once in `App.Formulas` (the `pp-canvas` starter template already has it) and screens only reference it.

Good:
```powerfx
// App.Formulas
fxSpinnerImage = "data:image/svg+xml;utf8," & EncodeUrl(
    "<svg xmlns='http://www.w3.org/2000/svg' width='180' height='180' viewBox='0 0 24 24'>
       <g fill='none' stroke-linecap='round' stroke-width='2'>
         <path stroke='" & fnColorToHex(fxTheme.Colors.Primary100) & "' stroke-dasharray='18' d='M12 3c4.97 0 9 4.03 9 9'>
           <animateTransform attributeName='transform' type='rotate' values='0 12 12;360 12 12' dur='1.5s' repeatCount='indefinite'/>
         </path>
         <path stroke='" & fnColorToHex(fxTheme.Colors.Neutral200) & "' opacity='0.2' d='M12 3a9 9 0 1 1 0 18a9 9 0 1 1 0-18Z'/>
       </g>
     </svg>"
);

// each screen
RD_cmp_LoadingSpinner.SpinnerImage: =fxSpinnerImage
RD_cmp_LoadingSpinner.Visible:      =ctxShowLoading
```

Bad:
```powerfx
RD_img_Spinner.Image: ='spinner.gif'          // fixed colour, not themeable
RD_ico_Spinner.Rotation: =Mod(RD_tmr_Spin.Value / 5, 360)    // timer-driven rotation
```

The splash shows the same `fxSpinnerImage` in an Image control, because no overlay is used there. A spinner shown in an Image control (the splash, or a project's own overlay) has `AccessibleLabel: =fxAppDefaults.Strings.Loading` and `TabIndex: =-1`: it is not interactive. The accessibility checker reports its `TabIndex`; we accept that result (`SKILL.md`, "Where we differ").

Spinner colours are theme tokens the design picks (default: the arc in the primary token, the faint ring in a neutral token), so the spinner follows the theme.

---

## HTML text control techniques

### **MUST** Set an HTML text control's `Size` to a theme size times `fxTheme.Other.PxToPtConversionFactor`
Our theme sizes are tuned for the modern text controls, whose `Size` Microsoft documents in points ([Text modern control](https://learn.microsoft.com/power-apps/maker/canvas-apps/controls/modern-controls/modern-control-text)). In Studio, an HTML text control at the same `Size` renders about a third larger, so multiply by the factor (0.75).

Good:
```powerfx
Size: =fxTheme.Typography.Size.BodyMD * fxTheme.Other.PxToPtConversionFactor
```

Bad:
```powerfx
Size: =fxTheme.Typography.Size.BodyMD
Size: =21
```

Classic controls take the same factor; modern controls do not (`pp-canvas-components` → `references/theme.md`). Inside a component, read it from `AppTheme.Other.PxToPtConversionFactor`. Sizes written inside the HTML (`font-size:…px`) are pixels and take no factor.

### Measure text width with a transparent HTML text control
Badges, pills and labels that hug their text need its rendered width, and character counts guess wrong for proportional fonts. Rotate the text with `writing-mode:vertical-rl` in an auto-height HTML text control: its height is then the text's width.

Good:
```powerfx
// RD_htm_StatusBadgeWidthCalc — visible, transparent text, outside the auto-layout flow so it takes no space:
// badge on a screen: a screen-level sibling placed before RD_conv_Screen (beneath it), measuring that one badge
// badge in a gallery row: inside the row template, before the row's container (beneath it), so each row measures its own text;
//   never in the screen's hidden container, which can't see ThisItem
// in a component: at its root, before the content
AutoHeight: =true
Color:      =Color.Transparent
X:          =0
Y:          =0
Width:      =RD_conv_Screen.Width   // wider than any line of text (in a gallery row: RD_gal_Requests.TemplateWidth; in a component: its own width, cmp_StatusBadge.Width)
Font:       =RD_lbl_StatusBadge.Font
Size:       =RD_lbl_StatusBadge.Size * fxTheme.Other.PxToPtConversionFactor   // ModernText label
// Classic/Label: Size: =RD_lbl_StatusBadge.Size (it already carries the factor)
// the div inherits font and size from the control; CSS needs a number for the weight
HtmlText:   =$"<div style='writing-mode:vertical-rl; white-space:nowrap;
                font-weight:{Switch(RD_lbl_StatusBadge.FontWeight, FontWeight.Bold, 700, FontWeight.Semibold, 600, FontWeight.Lighter, 300, 400)};'>{RD_lbl_StatusBadge.Text}</div>"
PaddingTop:    =0
PaddingBottom: =0

// the label (or its container) takes the measured width
RD_lbl_StatusBadge.Width: =RD_htm_StatusBadgeWidthCalc.Height
```

Bad:
```powerfx
RD_lbl_StatusBadge.Width: =Len(RD_lbl_StatusBadge.Text) * 9
```

- Copy font, size and weight from the label being measured, so a theme change updates both. Font and size go on the control (size with the factor), not in the HTML.
- Put padding on the badge container, not in the measurement.
- Keep the control visible. Microsoft Learn says a hidden modern Text control's `AutoHeight` height does not update when its text changes ([Text modern control](https://learn.microsoft.com/power-apps/maker/canvas-apps/controls/modern-controls/modern-control-text)). Moving it into a hidden container such as `RD_conv_HiddenControls` is an option only after a live check in Studio shows the measured width still follows the text.

### Colour inline text with `fnColorToHex`
Mixed-colour text (a required-field asterisk, an over-limit word count) is one HTML text control instead of two labels that must be aligned.

Good:
```powerfx
HtmlText: =$"Amount <font color='{fnColorToHex(fxTheme.Colors.Error100)}'>*</font>"
HtmlText: =$"<div style='text-align:right'><font color='{If(tmpWordCount > tmpWordLimit, fnColorToHex(fxTheme.Colors.Error100))}'>{tmpWordCount}</font> / {tmpWordLimit}</div>"
```

Bad:
```powerfx
HtmlText: ="Amount <font color='red'>*</font>"
```

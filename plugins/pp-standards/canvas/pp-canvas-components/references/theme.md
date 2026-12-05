# Theme (design tokens)

Every colour, font, font size, corner radius and spacing value in a canvas app comes from one named formula, `fxTheme`, in `App.Formulas`. Screens reference it directly; components receive it as `AppTheme`.

**The structure and rules below are the standard. The token names, values, fonts and sizes come from the project's design system, never from this file.** The names in the examples (`Primary100`, `Neutral00`, `Success10` …) are the example vocabulary: use it only for a project with no design system, and, in a project that uses the team library, for the tokens the library reads. Never copy a palette from this standard or from another project.

## Contents

- [Structure](#structure)
- [Colours](#colours)
  - [Build the colours from the project's palette](#build-the-colours-from-the-projects-palette)
- [Typography](#typography)
- [Border radius](#border-radius)
- [Spacing](#spacing)
- [Other](#other)
- [Rules](#rules)
- [Adding or changing a token](#adding-or-changing-a-token)

---

## Structure

```powerfx
fxTheme = {
    Colors:       { /* tonal ramps + semantic aliases */ },
    Typography:   { FontFamily: Font.'Segoe UI', Size: { /* named sizes */ } },
    BorderRadius: { S: 2 * fxDesignScale, M: 4 * fxDesignScale, L: 8 * fxDesignScale, XL: 12 * fxDesignScale },
    Spacing:      { '2XS': 1 * fxDesignScale, XS: 2 * fxDesignScale, S: 4 * fxDesignScale, M: 6 * fxDesignScale,
                    L: 8 * fxDesignScale, XL: 10 * fxDesignScale, '2XL': 12 * fxDesignScale, '3XL': 16 * fxDesignScale },
    Other:        { PxToPtConversionFactor: 0.75, BorderWidth: 1 * fxDesignScale }
};
```

Sizes, spacing and radius are Tablet-layout base values × `fxDesignScale` (1 Tablet layout, 2 Phone layout; `pp-canvas` → `references/responsive.md`).

Five groups, always these names (`Colors`, `Typography`, `BorderRadius`, `Spacing`, `Other`). Library components read these paths, so an app's `fxTheme` must keep them. The values in the record above are placeholders.

---

## Colours

### Build the colours from the project's palette
1. Read the palette in the project's design system (`AGENTS.md` → *Design*).
2. Name each token **as the design names it**, in `fxTheme` form: a step the design calls "Ocean 100" is `Ocean100`, "Stone 10" is `Stone10`. Never rename the design's colours to the example vocabulary.
3. Load **only the colours the app uses**. In a project that uses the team library, the tokens the library reads count as used. A step named by an alias counts as used.
4. Add the semantic aliases (`ScreenBG`, `Link`, `Action`, `Danger`, `ModalBG`, `SpinnerBG` …) and point each at the design's step for that purpose. `ModalBG` and `SpinnerBG` are the exception: an `RGBA` overlay (*Semantic aliases*).
5. No palette in the design and no answer when you ask: a throwaway prototype may use the example vocabulary below, marked as a placeholder.

Why: each project has its own design system. A palette copied from the standard or from another project gives every app the same look and drifts from the project's real design.

Good (a made-up design system that names its colours "Ocean", "Stone" and "Red"):
```powerfx
Colors: {
    Ocean100: ColorValue("#225588"),
    Stone00: ColorValue("#FFFFFF"), Stone10: ColorValue("#F4F4F4"), Stone40: ColorValue("#D0D0D0"), Stone90: ColorValue("#333333"),
    Red10: ColorValue("#FBEAEA"), Red100: ColorValue("#AA2222"),
    // Semantic aliases: keep each equal to the step it names
    ScreenBG: ColorValue("#F4F4F4"),   // Stone10
    Link: ColorValue("#225588"),       // Ocean100
    ModalBG: RGBA(0, 0, 0, 0.4),
    SpinnerBG: RGBA(0, 0, 0, 0.1)
}
```

Bad:
```powerfx
Colors: { Primary10: …, Primary20: …, /* … every step of the example ramps … */ }   // the standard's vocabulary copied, with steps the app never uses
```

### Example vocabulary
The standard's examples, a project with no design system, and the team library use these names. Each hue is a ramp from `10` (lightest) to `100` (the base value); brand hues also have a `Dark` ramp, `Dark10` (darkest) to `Dark90`, for pressed states and dark surfaces. A project's design system may use other names and steps.

| Ramp | Steps | Use |
|---|---|---|
| `Primary` | 10–100, `PrimaryDark` 10–90 | primary actions, links, active and selected states |
| `Secondary` | 10–100, `SecondaryDark` 10–90 | secondary emphasis, captions, filled buttons where the brand calls for it |
| `Neutral` | `00` (white) … `200` (black) | surfaces, borders, dividers, text, disabled states |
| `Success`, `Warning`, `Error`, `Info` | 10, 50, 100, 200 | status only |
| Accent hues (e.g. `Teal`, `Rose`) | as needed | charts and categorical data |

Which step plays which role (surfaces, page background, borders, text) is the design's; record the main ones as semantic aliases.

Status steps work in pairs (example vocabulary; use the design's steps for the same roles):

| Step | Use |
|---|---|
| `10` | banner or badge background |
| `50` | border and icon on that background |
| `100` | the status colour itself (filled button, icon on white) |
| `200` | text on a `10` background |

Text on a tint (badge or banner text on the `10` fill) is the darkest step of the same hue the design gives (`200` in the example vocabulary), and it must reach 4.5:1 contrast on the fill. If no step of that hue does, ask the design owner; never ship a pair that fails.

### **MUST** One `fxTheme` per app, passed straight to every component
The app has one theme record. In a project that uses the team library, it also contains every token the library's `AppTheme` expects, alongside the project's own tokens. Every instance gets `AppTheme: =fxTheme`. Never build a second theme record or a projection of `fxTheme` for the library: two records drift apart on the next colour change.

Why: library components read tokens by name, so a token the library expects but `fxTheme` lacks renders blank. Extra tokens do no harm. The example vocabulary is the target for the library; a library version that still reads older token names needs those names added to the project's `fxTheme` until the library is updated — keep them in the project, never in this standard.

Good:
```powerfx
// App.Formulas (library project): the tokens the library reads, plus the project's own
fxTheme = { Colors: { Primary100: …, Neutral00: …, Ocean100: … /* project token */ }, … };
// every instance
AppTheme: =fxTheme
```

Bad:
```powerfx
fxLibraryTheme = { Colors: { Primary100: fxTheme.Colors.Primary100, … }, … };   // a second theme
AppTheme: =fxLibraryTheme
```

If `compile_canvas` fails with an "unexpected error" that names no control, check these before anything else, and fix the real cause; never add a second theme:
- a token the library's `AppTheme` expects is missing from `fxTheme` (read the expected shape from an instance inserted in Studio, then sync) — add it to `fxTheme`;
- an empty record `={}` or `=Blank()` passed to a record input such as `ComponentStyle` — pass the fields you override, or the component's default record for an older library component, or leave the input unset on a component that reads `ComponentStyle` with `Coalesce`;
- a table with different columns passed to a table input — pass exactly the declared columns with `ShowColumns` (as `fxCurrentUserMenuItems` does for `cmp_MenuHeader`).

### Semantic aliases

Aliases name a purpose and point at a ramp value. Prefer the alias where one exists: `fxTheme.Colors.Link` says why, `fxTheme.Colors.Primary100` only says what, and only the alias survives the link colour changing.

| Alias | Purpose |
|---|---|
| `ScreenBG` | screen background |
| `Link` | hyperlinks |
| `Action` | primary actions (filled buttons, selected navigation) |
| `Danger` | destructive actions (Leave without saving, Delete): the design's destructive colour, or else its error status colour |
| `Email` | email addresses |
| `Caption` | captions and small emphasis |
| `ModalBG` | the semi-transparent overlay behind a modal |
| `SpinnerBG` | the semi-transparent overlay behind the loading spinner |

`ModalBG` and `SpinnerBG` are the only `RGBA` values in the theme, because they need alpha. A fully transparent fill or border is `Color.Transparent`, not a theme token.

---

## Typography

Font and sizes are the design's; the values below are placeholders and the names are the example vocabulary.

```powerfx
Typography: {
    FontFamily: Font.'Segoe UI',
    Size: {
        BodyXS: 10 * fxDesignScale, BodySM: 12 * fxDesignScale, BodyMD: 14 * fxDesignScale, BodyLG: 16 * fxDesignScale, BodyXL: 18 * fxDesignScale,
        HeadingXS: 10 * fxDesignScale, HeadingSM: 12 * fxDesignScale, HeadingMD: 14 * fxDesignScale, HeadingLG: 16 * fxDesignScale, HeadingXL: 18 * fxDesignScale,
        Button: 14 * fxDesignScale, Caption: 12 * fxDesignScale, Link: 14 * fxDesignScale, Email: 14 * fxDesignScale
    }
}
```

`Body*` and `Heading*` share values at each step but stay separate so they can diverge without a sweep. Use the semantically correct one: `HeadingMD` on a heading even though it equals `BodyMD`. Weight is set on the control, not in the theme; which weight headings use is the design's.

### Px to pt conversion

`Other.PxToPtConversionFactor` (0.75) applies to the `Size` property of classic controls (`Classic/Label`, `Classic/Button`, `Classic/TextInput`, `Classic/DropDown` …) and of the HTML text control: multiply the theme size by it on every one of them. Modern controls (`ModernText`, `ModernButton` …) take the theme size as it is. Pixel sizes written inside HTML, CSS or SVG markup (`font-size:…px`) take no factor.

---

## Border radius

`BorderRadius` holds the project's radius scale (for example `S`, `M`, `L`, `XL`) plus its semantic mapping: one token per element type the design names (`Button`, `Component`, `Card` …), each equal to the scale step the design assigns, like a colour alias. Screens and components read the semantic token, so changing which step cards use is one edit.

Good (placeholder values, × `fxDesignScale`):
```powerfx
BorderRadius: {
    S: 2 * fxDesignScale, M: 4 * fxDesignScale, L: 8 * fxDesignScale, XL: 12 * fxDesignScale,
    // Semantic mapping: keep each equal to the step it names
    Button: 4 * fxDesignScale,      // M
    Component: 4 * fxDesignScale,   // M
    Card: 8 * fxDesignScale         // L
}
// a card
RadiusTopLeft: =fxTheme.BorderRadius.Card
```

Bad: `RadiusTopLeft: =fxTheme.BorderRadius.L` on every card, so a design change to the card radius means finding every card.

A pill (a badge the design calls "full" or "pill") is not a scale step: set the radius to `Self.Height / 2` at the control, with no token.

In a library project, keep the scale steps the library reads.

---

## Spacing

Example scale (placeholder values and uses; the project's design sets both). If the design gives spacing values without names, name them `XS`, `S`, `M`, `L`, `XL`, `'2XL'` from the smallest up (add `'3XL'` and so on for more values).

| Token | Value (× `fxDesignScale`) | Use |
|---|---|---|
| `'2XS'` | 1 | hairline offsets |
| `XS` | 2 | icon to text |
| `S` | 4 | related items; default gap |
| `M` | 6 | inside a card |
| `L` | 8 | between fields |
| `XL` | 10 | between groups; button padding |
| `'2XL'` | 12 | section and modal padding |
| `'3XL'` | 16 | page padding; the step that holds the default icon size, 16 (`pp-canvas-visuals`) |

Tokens that start with a digit are written in single quotes: `fxTheme.Spacing.'2XL'`.

---

## Other

`Other` holds cross-cutting constants that are not colour, type, radius or spacing: `PxToPtConversionFactor` and `BorderWidth`.

`BorderWidth` is the border and divider width: default `1 * fxDesignScale`, or the design's value. Write `BorderThickness: =fxTheme.Other.BorderWidth` (inside a component, `Self.AppTheme.Other.BorderWidth`; a divider rectangle's height is the same token), never a literal. The theme has no control-size tokens. Inside a component, a fixed size (an icon's width, a button's width) is a `ComponentStyle` default derived from a `Self.AppTheme` token (`Icon.Size: Self.AppTheme.Spacing.'3XL'`, `Button.Width: Self.AppTheme.Spacing.'3XL' * 5`), never a literal: a sealed component cannot read `fxDesignScale`, but the `fxTheme` the host passes already carries it (`building-a-component.md`). At app level, fixed sizes follow `pp-canvas`: an `fxAppDefaults.Layout` value (Tablet-layout base × `fxDesignScale`), never a literal in a screen; the one exception is the icon size, the spacing token that holds the design's icon size (default 16 × `fxDesignScale`, `'3XL'` in the example scale; `pp-canvas-visuals`). Otherwise spacing tokens are for padding, gap and offsets only.

---

## Rules

### **MUST** No colour literals in screen or control properties — colours come from `fxTheme`
A literal is invisible to a theme change: the next rebrand misses it and the screen drifts. `RGBA(...)`, `ColorValue(...)`, hex strings and named colours (`Color.White`, `Color.Blue`) are all literals. `Color.Transparent` is allowed because it is a platform constant meaning "no colour", not a palette colour; never add a `Transparent` token to `fxTheme`.

Good:
```powerfx
Fill: =fxTheme.Colors.Neutral00
Color: =fxTheme.Colors.Neutral200
BorderColor: =fxTheme.Colors.Neutral40
Fill: =Color.Transparent
```

Bad:
```powerfx
Fill: =RGBA(255, 255, 255, 1)
Color: =ColorValue("#000000")
BorderColor: =Color.LightGray
```

### **MUST** The only accepted colour literals are the `fxTheme` record, component default theme records and icon placeholder fills
Two places need literal values to exist at all: the theme itself, and a component's default `AppTheme`, which must render in the library editor where no app theme exists. Two placeholder fills are also allowed: the `#000000` placeholder fill in `fxSVG` icons, and a neutral placeholder fill in a component's default icon; both are recoloured where used. Nowhere else — including a component's `ComponentStyle` default, an instance override or a gallery template.

Good:
```powerfx
// App.Formulas
fxTheme = { Colors: { Neutral00: ColorValue("#FFFFFF"), … }, … };
// component ComponentStyle default
Fill: Self.AppTheme.Colors.Neutral00
```

Bad:
```powerfx
// component ComponentStyle default
Fill: ColorValue("#FFFFFF")
```

### Padding, gap and offsets come from `fxTheme.Spacing`
Spacing literals produce a page of slightly different gaps that cannot be tuned together. Use the same token wherever the value is repeated, including height formulas that add up padding and gap.

Good:
```powerfx
PaddingTop: =fxTheme.Spacing.'2XL'
LayoutGap: =fxTheme.Spacing.S
Height: =fxTheme.Spacing.'2XL' * 2 + XX_lbl_Title.Height + fxTheme.Spacing.S + XX_lbl_Body.Height
```

Bad:
```powerfx
PaddingTop: =24
LayoutGap: =10
Height: =24 + XX_lbl_Title.Height + 8 + XX_lbl_Body.Height + 24
```

### Fonts, sizes and radii come from the theme
Same reason as colour: one change in `fxTheme` must restyle the whole app.

Good:
```powerfx
Font: =fxTheme.Typography.FontFamily
Size: =fxTheme.Typography.Size.HeadingMD
RadiusTopLeft: =fxTheme.BorderRadius.M
```

Bad:
```powerfx
Font: =Font.'Segoe UI'
Size: =28
RadiusTopLeft: =8
```

### Multiply the `Size` of classic controls and HTML text by `PxToPtConversionFactor`; modern controls take the theme size
Our theme sizes are tuned for modern controls. A classic control or an HTML text control at the same `Size` renders about a third larger than the modern text beside it. Pixel sizes inside HTML, CSS or SVG markup take no factor.

Good:
```powerfx
XX_htm_Summary.Size:  =fxTheme.Typography.Size.BodyMD * fxTheme.Other.PxToPtConversionFactor
btn_CardAction.Size:  =cmp_Card.AppTheme.Typography.Size.Button * cmp_Card.AppTheme.Other.PxToPtConversionFactor   // Classic/Button
XX_lbl_Title.Size:    =fxTheme.Typography.Size.HeadingMD                                                         // ModernText: no factor
```

Bad:
```powerfx
btn_CardAction.Size: =cmp_Card.AppTheme.Typography.Size.Button     // Classic/Button: text a third too large
XX_lbl_Title.Size:   =fxTheme.Typography.Size.HeadingMD * fxTheme.Other.PxToPtConversionFactor   // ModernText: too small
```

### Colours inside HTML or SVG come from the theme, converted to hex
HTML and SVG need colour as text. Convert the token with a hex helper function from `App.Formulas` rather than typing the hex.

Good:
```powerfx
fnColorToHex(scpColor: Color): Text = Mid(JSON(scpColor), 2, 7);
HtmlText: =$"<span style='color:{fnColorToHex(fxTheme.Colors.Link)}'>{ThisItem.Url}</span>"
```

Bad:
```powerfx
HtmlText: =$"<span style='color:#336699'>{ThisItem.Url}</span>"
```

### Use status ramps only for status
If a button is green because green looks nice, the user reads it as "success". Use the `Action` alias (the design's primary-action colour) for emphasis, or add a token. A destructive action uses the `Danger` alias, even when it points at the error status colour, so the purpose stays readable.

Good:
```powerfx
Fill: =Switch(ThisItem.Status,
    'Status (Requests)'.Approved, fxTheme.Colors.Success10,
    'Status (Requests)'.Rejected, fxTheme.Colors.Error10,
    fxTheme.Colors.Neutral20)
Color: =Switch(ThisItem.Status,
    'Status (Requests)'.Approved, fxTheme.Colors.Success200,
    'Status (Requests)'.Rejected, fxTheme.Colors.Error200,
    fxTheme.Colors.Neutral200)
```

When more than one control shows a status (a badge in every gallery row, a detail header), map status to colours once in `App.Formulas` and read the map everywhere (`pp-canvas` standing rule "one home per fact"). A new status is then one row, not an edit on every screen.

```powerfx
// App.Formulas: the project's own map, one row per status
fxStatusStyles = Table(
    {Status: 'Status (Requests)'.Approved, Fill: fxTheme.Colors.Success10, Border: fxTheme.Colors.Success50, Text: fxTheme.Colors.Success200, Chart: fxTheme.Colors.Success100, BadgeStatus: "Success"},
    {Status: 'Status (Requests)'.Rejected, Fill: fxTheme.Colors.Error10,   Border: fxTheme.Colors.Error50,   Text: fxTheme.Colors.Error200,   Chart: fxTheme.Colors.Error100,   BadgeStatus: "Error"}
);
// badge in a gallery row
Fill:  =Coalesce(LookUp(fxStatusStyles, Status = ThisItem.Status).Fill, fxTheme.Colors.Neutral20)
Color: =Coalesce(LookUp(fxStatusStyles, Status = ThisItem.Status).Text, fxTheme.Colors.Neutral200)
// a cmp_StatusBadge instance outside a gallery
Status: =LookUp(fxStatusStyles, Status = ctxSelectedRequest.Status).BadgeStatus
```

When the app has a badge component (`cmp_StatusBadge`), the map also holds each status's `BadgeStatus`: the value of the component's `StatusTypes` member for that hue (`App.Formulas` cannot read an instance's `Self.StatusTypes`). Instances set `Status: =LookUp(fxStatusStyles, Status = <value>).BadgeStatus`, so the map stays the one home and the badge never needs a second status list. Leave out `BadgeStatus` when the app has no badge component. Keep `Border` only when the design's badges have a border; the hue's `50` step must then be in `fxTheme`. A chart by status reads its colour from the map's `Chart` column (the hue's `100` step; `pp-canvas-visuals` → `references/charts.md`); leave `Chart` out when the app has no status chart.

Bad:
```powerfx
// a call-to-action button
Fill: =fxTheme.Colors.Success100
```

---

## Adding or changing a token

### Add a token to `fxTheme` instead of writing a one-off value
A value that is not in the theme today will be needed again tomorrow. Add it once, under the right group, after checking it does not already exist under another name or alias.

Good:
```powerfx
// fxTheme.Colors
Highlight: ColorValue("#FFF4CE"),   // DESIGN: value from the project's design system (placeholder here)
// screen
Fill: =fxTheme.Colors.Highlight
```

Bad:
```powerfx
// one screen
Fill: =ColorValue("#FFF4CE")
```

A new status colour gets the status steps the app uses, in the same roles as the other status ramps (`10` fill, `50` border or icon, `100` the colour, `200` text in the example vocabulary). Its values come from the project's design system; if the design has no colour for this status, ask the design owner — never pick hex values. First check whether an existing ramp fits (`Warning` for on hold, `Neutral` for inactive); add a new ramp only when none does. A project-specific ramp goes in the project's `fxTheme` and in the defaults of the project's own components, never in the library. Add the new status to the status-to-colour map (see "Use status ramps only for status"), and to the project's `fxEnum` if it is not a Dataverse choice. If the app has `cmp_StatusBadge`, add the hue to its `StatusTypes` output, its colour `Switch` and its default `AppTheme`.

When a token is added to the standard theme or a standard value changes, update the library components' default `AppTheme` records in the same change. `fxSVG` icons hold only the `#000000` placeholder fill, so they never need updating.

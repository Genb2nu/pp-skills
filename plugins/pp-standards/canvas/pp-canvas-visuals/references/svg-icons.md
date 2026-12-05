# SVG icons

How our team stores, colours and sizes icons in canvas apps.

Token names are the example vocabulary (`pp-canvas-components` → `references/theme.md`); use the project's own, and add a step the project's theme lacks to `fxTheme` first, from the design system.

## Contents
- [Data URIs](#data-uris)
- [The `fxSVG` icon set](#the-fxsvg-icon-set) (incl. getting icons from Fluent)
- [Recolouring with `fnOverrideSVGColor`](#recolouring-with-fnoverridesvgcolor)
- [Icon inputs on components](#icon-inputs-on-components)
- [Sizing](#sizing) (incl. tappable icons)

---

## Data URIs

### **MUST** Build every SVG image as `"data:image/svg+xml;utf8," & EncodeUrl(<svg>)`
Unencoded `#`, `%` and `<` break the URI and the image renders blank. One shape everywhere also lets `fnOverrideSVGColor` find colours, because it searches the encoded text.

Good:
```powerfx
"data:image/svg+xml;utf8," & EncodeUrl("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 20 20' fill='#000000'><path d='…'/></svg>")
```

Bad:
```powerfx
"data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' fill='#000000'><path d='…'/></svg>"   // # cuts the URI
"data:image/svg+xml;base64," & …                                                                        // cannot be recoloured
```

### Write attribute values inside SVG with single quotes
A double quote ends the Power Fx string; doubled quotes (`""`) work but make icons unreadable and hard to paste.

Good:
```powerfx
"<path d='M3 5c0-1.1.9-2 2-2h8…Z'/>"
```

Bad:
```powerfx
"<path d=""M3 5c0-1.1.9-2 2-2h8…Z""/>"
```

---

## The `fxSVG` icon set

### Icons live in `fxSVG` in `App.Formulas`, one member per icon
One record means one place to find, replace or audit an icon, and screens reference icons by meaning. `fxSVG` sits in its own `//-----SVG-----//` banner section.

Good:
```powerfx
//-----SVG-----//
fxSVG = {
    Search: "data:image/svg+xml;utf8," & EncodeUrl("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 20 20' fill='#000000'><path d='…'/></svg>"),
    Save:   "data:image/svg+xml;utf8," & EncodeUrl("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 20 20' fill='#000000'><path d='…'/></svg>")
};
```

Bad:
```powerfx
// SVG pasted straight into a screen control
RD_img_Save.Image: ="data:image/svg+xml;utf8," & EncodeUrl("<svg …><path d='…'/></svg>")
```

### Name icons for what they mean, never for their colour
A colour in the name goes stale when the theme changes, and colour is decided where the icon is used.

Good: `Save`, `Reload`, `ClipboardCheckmark`, `PersonStar`

Bad: `Save_White`, `ReloadBlue`, `Publish_Disabled`

### Use one icon set per app: the design's (default: Fluent UI System Icons, 20px regular)
Icons from one set share stroke weight and padding, so they line up in menus and buttons. Keep one `viewBox` size and a single placeholder fill per icon. With the default set, paste the 20px regular SVG with `viewBox='0 0 20 20'` (use a larger size only when the 20px icon does not exist) and keep a single placeholder fill (`fill='#000000'`) on the root `<svg>`; the real colour is applied where the icon is used.

Good:
```powerfx
"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 20 20' fill='#000000'><path d='…'/></svg>"
```

Bad:
```powerfx
"<svg … viewBox='0 0 24 24'><path fill='#1A5FB4' d='…'/><path fill='#C0C0C0' d='…'/></svg>"   // other set, colours baked in
```

### With the default set, get icons from the Fluent repository and convert them with our script
**First check `fxSVG`.** The starter `App.Formulas` already has `Home`, `Help` and `Dismiss`. Add a member only for an icon that is not there; a second member with the same name does not compile, and a second name for the same icon splits its uses.

**Ask when the icon is only a picture.** A screenshot or mock-up doesn't say which icon it shows. If no `fxSVG` member is clearly the same drawing, name the closest candidates (the existing member you would reuse, and the Fluent icon names that look like it) and ask the user which one before building. A silently picked look-alike is a wrong icon the reviewer has to spot.

**Find** the icon by meaning in the catalog: [icons_regular.md](https://github.com/microsoft/fluentui-system-icons/blob/main/icons_regular.md) (MIT licence). Each icon folder's `metadata.json` lists its sizes, styles and search keywords.

**Convert** with `scripts/fluent_icon.py` in this skill's folder. It downloads the SVG and prints a ready `fxSVG` member in our format:

```bash
python <skill folder>/scripts/fluent_icon.py "data pie" --member Dashboard
# Dashboard: "data:image/svg+xml;utf8," & EncodeUrl("<svg viewBox='0 0 20 20' fill='#000000' …><path d='…'/></svg>"),
```

Options: `--size` (default 20), `--style regular|filled` (default regular), `--member` (default: the icon name in PascalCase). Paste the output into `fxSVG`; drop the trailing comma if it is the last member. Names with acronyms work in any case (`"document pdf"` finds the `Document PDF` folder); the script tries the name as typed, title case and upper-case short words.

**By hand**, if the script cannot run, download `assets/<Icon Name>/SVG/ic_fluent_<icon_name>_20_regular.svg` from the repository and:
1. Replace every `"` with `'`.
2. On the root `<svg>`, change `fill='none'` to the placeholder `fill='#000000'`.
3. Delete the `fill` attribute from every `<path>`.
4. Keep `viewBox='0 0 20 20'`; width and height are not needed.

**No Fluent icon fits?** Say so and agree a custom icon with the team rather than borrowing from another icon set. A custom icon uses the same format: `viewBox='0 0 20 20'`, placeholder fill on the root, no fills on paths.

---

## Recolouring with `fnOverrideSVGColor`

### **MUST** Recolour every `fxSVG` icon at the point of use with a theme token
The theme owns colour. One stored icon serves every colour, and no hex value is duplicated outside `fxTheme`.

Good:
```powerfx
Icon:  =fnOverrideSVGColor(fxSVG.Save, fxTheme.Colors.Primary100)
Image: =fnOverrideSVGColor(fxSVG.Reload, If(Self.DisplayMode = DisplayMode.Disabled, fxTheme.Colors.Neutral60, fxTheme.Colors.Primary100))
```

Bad:
```powerfx
Image: =fxSVG.Reload_Disabled                                   // colour-variant member
Image: =Substitute(fxSVG.Reload, "%23000000", "%231A5FB4")      // literal hex
```

### Keep `fnColorToHex` and `fnOverrideSVGColor` in `App.Formulas` exactly as below
Every app recolours the same way, so icons copied between apps keep working.

```powerfx
//-----User Defined Functions-----//
fnColorToHex(scpColor: Color): Text = Mid(JSON(scpColor), 2, 7);

fnOverrideSVGColor(scpSVG: Text, scpColor: Color): Text =
With(
    {
        // First fill/stroke colour that isn't 'none', e.g. "%23000000" or "white"
        tmpCurrentColor: First(
            Filter(
                MatchAll(
                    scpSVG,
                    "(?:fill|stroke)%3D%27(?<SVGColor>%23[0-9A-Fa-f]{3,8}|[A-Za-z]+)%27"
                ),
                SVGColor <> "none"
            )
        ).SVGColor,
        tmpNewColor: EncodeUrl(fnColorToHex(scpColor))
    },
    If(
        IsBlank(tmpCurrentColor),
        scpSVG,
        Substitute(scpSVG, "%27" & tmpCurrentColor & "%27", "%27" & tmpNewColor & "%27")
    )
);
```

How it works, and what follows from it:

- **`fnColorToHex`** — `JSON()` of a colour is a quoted `"#RRGGBBAA"`; `Mid(…, 2, 7)` keeps `#RRGGBB`. Alpha is dropped, so pass solid colours.
- **It reads the encoded data URI.** `EncodeUrl` turns `fill='#000000'` into `fill%3D%27%23000000%27`; the pattern looks for `fill=` or `stroke=` followed by a quoted hex or named colour. Pass the full data URI (an `fxSVG` member), never raw SVG text.
- **It finds the first colour that is not `none`.** `fill='none'` on the root is skipped, so outline icons (`fill='none' stroke='#000000'`) recolour too.
- **It replaces every occurrence of that one colour**, matched with its surrounding quotes so a colour inside a path's `d` data is never touched. A second, different colour stays as it is — another reason icons carry a single colour.
- **No colour found → the icon is returned unchanged**, so a broken pattern fails safe instead of blanking the image.

### Inside a component, convert a colour with `Mid(JSON(<colour>), 2, 7)`
Our components stay sealed and never call the app's functions (see `pp-canvas-components`), so the conversion is written inline. Screens and app formulas use `fnColorToHex`.

Good:
```powerfx
// inside cmp_SectionHeader
"background:linear-gradient(90deg, " & Mid(JSON(cmp_SectionHeader.AppTheme.Colors.Primary100), 2, 7) & " 5%, …)"
```

Bad:
```powerfx
"background:linear-gradient(90deg, #1A5FB4 5%, …)"
```

---

## Icon inputs on components

### An icon input is a Text property that accepts a built-in icon name, an SVG data URI or an app image
Callers can use whichever they have without the component changing. Inside, show an icon control for a built-in name and an Image control otherwise; exactly one is visible.

Good:
```powerfx
// custom property
LeftIcon:  DataType: Text   Default: ="ArrowLeft"   // built-in name, an fxSVG member, or an app image

// inside the component
ico_SubPageHeaderLeftIcon.Icon:      =cmp_SubPageHeader.LeftIcon
ico_SubPageHeaderLeftIcon.IconColor: =cmp_SubPageHeader.ComponentStyle.LeftIconColor
ico_SubPageHeaderLeftIcon.Visible:   =!img_SubPageHeaderLeftIcon.Visible
img_SubPageHeaderLeftIcon.Image:     =cmp_SubPageHeader.LeftIcon
img_SubPageHeaderLeftIcon.Visible:   =IsMatch(Self.Image, "svg", MatchOptions.Contains) ||
                                      IsMatch(Self.Image, "appres", MatchOptions.Contains) ||
                                      IsMatch(Self.Image, "data:image", MatchOptions.Contains)
```

Bad:
```powerfx
// two inputs the caller must keep in sync
LeftIconName: "ArrowLeft"
LeftIconSvg:  ""
```

### The caller recolours an SVG before passing it in
Microsoft's Icon control colours its built-in icons ([Shape and icon controls](https://learn.microsoft.com/power-apps/maker/canvas-apps/controls/control-shapes-icons)); an SVG shown in an Image control keeps the colour in its markup. Recolouring at the call site also keeps component and screen colours in the same theme token.

Good:
```powerfx
RD_cmp_SaveButton.Icon: =fnOverrideSVGColor(fxSVG.Save, fxTheme.Colors.Neutral00)
RD_cmp_Menu.Items:      =Table({MenuName: fxEnum.MenuNames.FAQ, MenuIcon: fnOverrideSVGColor(fxSVG.Help, fxTheme.Colors.Neutral200)}, …)
```

Bad:
```powerfx
RD_cmp_SaveButton.Icon: =fxSVG.Save     // keeps the placeholder black on a coloured button
```

A component's own default icon is the one place a stored SVG lives outside `fxSVG`. Make it a recognisable icon for the component's purpose (a Fluent icon from the script), in a neutral fill, never a plain ring or square: on the component's own canvas a shape with nothing in it looks like a broken image.

---

## Sizing

### Icon images are square and sized from a theme or component size input
A fixed pixel number per screen drifts; a square box stops the image distorting.

Good:
```powerfx
// on a screen: the design's icon size (default 16 × fxDesignScale: the spacing token that holds it, '3XL' in the example scale)
RD_img_HeaderIcon.Width: =fxTheme.Spacing.'3XL'
// inside a component
img_DataTileIcon.Width:  =Coalesce(cmp_DataTile.ComponentStyle.Icon.Size, cmp_DataTile.AppTheme.Spacing.'3XL')   // token default, as in the component template
img_DataTileIcon.Height: =Self.Width
// icon inside a tile, as a share of the tile
img_DataTileIcon.Width:  =Parent.Width * cmp_DataTile.IconSizePercentage%
```

Bad:
```powerfx
img_DataTileIcon.Width:  =37
img_DataTileIcon.Height: =40
```

### A tappable icon keeps its image size but gets a tap area of at least 44px
Microsoft's canvas layout policy asks for 44px in each interactive dimension for icon-only buttons (`references/LayoutPolicies.md`, "TouchTarget44"); we comply. The drawing stays at the icon size, and the control that takes `OnSelect` is at least `44 * fxDesignScale` square (`fxDesignScale` doubles it in a Phone-layout app). Either pad the Image control itself, or put the image in a container or transparent button of that size that owns `OnSelect`. A tappable icon has `TabIndex: =0` and an `AccessibleLabel` saying what it does; a decorative icon has `TabIndex: =-1` and `AccessibleLabel: =""` (Microsoft's accessibility checks: `references/QAChecks.md`). Studio's accessibility checker still reports decorative images; we accept that result (`SKILL.md`, "Where we differ").

Good:
```powerfx
// RD_img_Home: icon drawn at '3XL', tap area from the project's Layout value (TapTargetSize: 44 * fxDesignScale)
Image:          =fnOverrideSVGColor(fxSVG.Home, fxTheme.Colors.Neutral200)
Width:          =fxAppDefaults.Layout.TapTargetSize
Height:         =Self.Width
PaddingTop:     =(Self.Width - fxTheme.Spacing.'3XL') / 2     // same for all four sides
AccessibleLabel: =fxAppDefaults.Strings.AccessibleLabels.Home  // the project's own string
TabIndex:       =0
OnSelect:       =Navigate(scr_Home)
```

Bad:
```powerfx
// RD_img_Home: hit area only as big as the drawing, no label
Width:    =fxTheme.Spacing.'3XL'
OnSelect: =Navigate(scr_Home)
```

### Size the image control, not the SVG
The `width`/`height` in the stored SVG are only a fallback; the `viewBox` keeps the drawing proportional at any control size. Do not edit `width`, `height` or `viewBox` per use — make the control bigger or smaller instead.

# Audit: design-neutral canvas standards (2026-11-28)

Read-only audit of `pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals` (SKILL.md, references, templates, scripts) and `templates/project/AGENTS.md`. Question asked of every rule: **is this how we build whatever the design, or is it one look written down as the standard?**

Classes:
- **KEEP**: method; applies to any design.
- **PARAM**: a design choice stated as the rule. Rewrite as "take X from the project's design (control spec / `AGENTS.md` *Design*); if none is given, ask, or use the labelled placeholder".
- **REMOVE**: project residue, not method.
- **UNSURE**: needs a team decision; reason given.

Line numbers are for the files at commit `546aa97`.

---

## 1. Summary

| Class | Rows |
|---|---|
| KEEP | 147 |
| PARAM | 91 |
| REMOVE | 3 |
| UNSURE | 6 |

(Rows in section 2. One row can cover a range of lines, so the counts show where the decisions are, not how much text changes.)

Most files are already sound on method: naming, error handling, `App.Formulas` structure, the component contract, the theme *mechanism*, chart geometry and accessibility contain almost no lock-in. The lock-in sits in **templates and the screen-structure rules**. The templates are where the AI copies from, so a placeholder look there becomes every app's look. The 2026-11-28 pass already added "use the library only when the project uses it" in several places, but the templates, the brief to Microsoft's builders and the *Where we differ* rows still assume the library's look.

### The biggest lock-ins

1. **The screen structure is fixed as the standard** (`screens-and-layout.md:137-153`, `SKILL.md:108,124`, `screen-skeleton.pa.yaml:18-30`): menu header at the top, a fixed header with content scrolling underneath, a sub-page header, content capped at 720 and centred. That is one layout. The method underneath is narrower: overlays are screen-level siblings after the root; when the design has fixed chrome, one content container owns the scroll; no `X`/`Y` except overlays.
2. **`screen-skeleton.pa.yaml` is library-shaped from top to bottom**: `cmp_MenuHeader`, `cmp_SubPageHeader`, `cmp_Button` ×2, `cmp_Modal`, `cmp_LoadingSpinner`, a bordered white card section, buttons right-aligned. The header comment at :11-12 says "only when the project uses the library", but 5 of the 9 visible controls are library instances, so a non-library project gets nothing to start from.
3. **The `fxTheme` token vocabulary is the required palette** (`App.Formulas.fx:151` "keep every group and token name", `theme.md:35,43,55-63`, decision 0005): `Primary/Secondary` with `Dark` ramps 10–90, `Neutral00–200`, `Teal`/`Rose` accents. The *groups* (`Colors`, `Typography`, `BorderRadius`, `Spacing`, `Other`) and the "one record, no literals" rule are method. The ramp names and steps belong to one design system. A project with its own design system has its own tokens.
4. **The four required screens** (`SKILL.md:62`, `screens-and-layout.md:17-30`) are written as "every app has", while `app-formulas.md:62` says "Bad: building `scr_NonAuthorized` and `scr_Maintenance` unasked". The two rules **contradict** each other. The method is that the no-access and maintenance *states* must be handled and a failed roles call never routes to no-access. Whether each state is its own screen, and what it looks like, is design.
5. **Confirmations must use the library `cmp_Modal`** (`SKILL.md:72,125`, `screens-and-layout.md:207,231`). The method is "an in-app, themed modal driven by `ctxShow…`/`ctx…Details`, never `Confirm()`". Which modal is design.
6. **Breakpoints 540 / 1124 "everywhere"** (`responsive.md:51-52`, `SKILL.md:77,121`, `App.Formulas.fx:134`). The method is one breakpoint set per app, in `fxEnum`, scaled by `fxDesignScale`, read by every layout formula. The values are the design's, with 540/1124 as the default.
7. **`fxAppDefaults.Layout` values are presented as the answer** (`App.Formulas.fx:25-37`, `app-formulas.md:96,111`): 720 max width, 320 modal, 48 sub-page header, 320 menu height, 120 splash logo. Two of them only exist for library components.
8. **The splash look** (`scr_Splash.pa.yaml:62-158`, `screens-and-layout.md:58,115`): a centred logo, the app name, a spinner and a "Product of {Owner}" credit line. The bootstrap (hidden init button, roles first, failure + Retry) is method. The content and layout are design.
9. **One icon set, Fluent 20px regular** (`pp-canvas-visuals/SKILL.md:43`, `svg-icons.md:72`, `App.Formulas.fx:210`). The method is one set per app, a single placeholder fill and recolouring at the point of use. Fluent is the default, not the rule.
10. **Visual shapes written as rules**: the status badge is a pill (`pp-canvas-visuals/SKILL.md:63`, `generated-graphics.md:133-142`), the progress bar has rounded ends with the label above (`SKILL.md:60,101`), pie legends sit under the chart and bar legends top-right (`charts.md:317`), and every wizard uses the library `cmp_Stepper` "so steps look the same across apps" (`library-catalog.md:294`).

### Contradiction to fix first
`pp-canvas/SKILL.md:62` and `screens-and-layout.md:17` ("Every app has … `scr_NonAuthorized`, `scr_Maintenance`") against `app-formulas.md:62` ("Bad: building `scr_NonAuthorized` and `scr_Maintenance` unasked"). Resolve it with the states-not-screens rewrite in row S-62 below.

### Decision that needs revisiting
**Decision 0005** fixes the generic token names as *the* standard. Under the user's instruction they become the **default vocabulary** for projects without a design system, and the vocabulary the team library reads. A project with its own design system maps its tokens into `fxTheme`'s five groups under its own names (and adds the library's names only if it uses the library). That is a team decision (UNSURE U-1). It changes the wording of `theme.md` and the template, not the mechanism.

---

## 2. Findings per file

### `pp-canvas/SKILL.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| S-18 | 18 | "colours, spacing and type from `fxTheme`" | KEEP | — |
| S-22 | 22 | "Follow the project's design. Use the team component library only when…" | KEEP | Point to the `AGENTS.md` *Design* table (section 3). |
| S-30 | 30-37 | naming rules | KEEP | — |
| S-40 | 40-47 | No `OnStart`, `fxAppDefaults`, `fxConfig`, role flags, banners | KEEP | — |
| S-46 | 46 | "the menu is `fxMenuItems`" | KEEP | Navigation as data is method; the shape of its columns follows the project's navigation control (A-199). |
| S-48 | 48 | "Start screen `scr_Splash`" | KEEP | The bootstrap screen is method; its look is not (see splash rows). |
| S-49 | 49 | ask the user to set Responsive display settings | KEEP | — |
| S-52 | 52-59 | error handling, save idiom, validation | KEEP | — |
| S-62 | 62 | "Every app has `scr_Splash`, `scr_Home`, `scr_NonAuthorized`, `scr_Maintenance`" | PARAM | "Every app handles three start-up outcomes: no access, maintenance, and roles failed. Whether each is a screen and how it looks comes from the design; default: `scr_NonAuthorized` / `scr_Maintenance` from the template." Also resolves the contradiction with `app-formulas.md:62`. |
| S-63 | 63-65 | roles first, failed roles never to non-authorized, persona switch | KEEP | — |
| S-66 | 66-68 | `OnHidden` resets, hidden init buttons, auto-layout only, overlays `X`/`Y` | KEEP | — |
| S-69 | 69 | computed-height containers never stretch children | KEEP | — |
| S-70 | 70-71 | modal ctx variables; size from wrapper by name | KEEP | — |
| S-72 | 72 | "Confirmations use the library `cmp_Modal`, never `Confirm()`." | PARAM | "Confirmations use an in-app themed modal (the library `cmp_Modal` when the project uses the library, otherwise the project's modal), never `Confirm()`." |
| S-73 | 73 | unsaved work: `ctxIsDirty`, NavigateDirty / Leave | KEEP | — |
| S-76 | 76 | `fxDesignScale` from `AGENTS.md` | KEEP | — |
| S-77 | 77 | "Breakpoints … (SM `540 * fxDesignScale`, MD `1124 * fxDesignScale`)" | PARAM | "Breakpoints live once in `fxEnum.ScreenBreakPoints` (values from the design; default 540 / 1124), × `fxDesignScale`." |
| S-78 | 78-82 | one screen per purpose; release min widths; branch high; no bare numbers | KEEP | — |
| S-103 | 103 | "A feature screen (fixed header, scrolling content, …)" | PARAM | "A feature screen (hidden init buttons, content container, loading and modal overlays; header and navigation per the project's design)". |
| S-108 | 108 | "the root does not scroll, `<Abbr>_conv_Content` under the fixed header owns the scroll" | PARAM | Brief: "state the project's screen structure from its control spec. Always: overlays are screen-level siblings after the root. If the design has fixed chrome, one content container owns the scroll." Also: "the library components to use" → "the project's components to use". |
| S-110 | 110 | library check before any button, input, header, modal, spinner | KEEP | Already conditional. The stand-in rule applies only in library projects; fine. |
| S-116 | 116-120 | differ rows: naming, `Screen1`, `OnStart`, `Navigate`, prefixes | KEEP | — |
| S-121 | 121 | differ row: "(540 / 1124 × `fxDesignScale`)" | PARAM | "…branch on `fxIsMobileLayout` / `fxEnum.ScreenBreakPoints` (the project's values), never on literal widths". |
| S-122 | 122-123 | differ rows: typed validation; Notify as confirmation | KEEP | (see U-3 on the confirmation step) |
| S-124 | 124 | differ row: "Root … does not scroll; `<Abbr>_conv_Content` under the fixed header owns the scroll" | PARAM | Keep only the method half: "Overlays (modals, spinner) are screen-level siblings after the root, with the hidden controls container before it. Root scrolling follows the project's design; with fixed chrome, one content container owns the scroll." |
| S-125 | 125 | differ row: "use the library `cmp_Modal` … so dialogs share the theme" | PARAM | "use an in-app modal (the library `cmp_Modal` or the project's own) so dialogs share the theme; never `Confirm()`". |
| S-126 | 126-127 | differ rows: colours only from `fxTheme`; stretch exception | KEEP | — |

### `pp-canvas/references/screens-and-layout.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| L-17 | 17-28 | "Every app has `scr_Splash`, `scr_Home`, `scr_NonAuthorized` and `scr_Maintenance`" | PARAM | As S-62: required *states*, with screens as the default; the "Why" stays. |
| L-30 | 30 | "They have no menu header and load no data" | PARAM | Keep "load no data and offer no navigation to screens the user cannot use"; drop "menu header". |
| L-37 | 37 | "a button on `scr_Home` opening a modal" | PARAM | "a control placed where the design puts test tools (default: a button on the landing screen)". The three MUST conditions stay. |
| L-50 | 50-113 | splash bootstrap formula, roles contract, failure rule | KEEP | — |
| L-58 | 58 | "logo, app name, themed SVG spinner, owner text" | PARAM | "splash content per the design (default: logo, app name, spinner)". |
| L-115 | 115 | "Splash content (logo, name, owner text) reads `fxAppDefaults.App`" | KEEP | The mechanism (content from `fxAppDefaults.App`) stays; the list follows the design. |
| L-121 | 121-126 | hidden Initialize / RefreshData | KEEP | — |
| L-133 | 133-135 | containers not coordinates; `conv`/`conh`/`con` | KEEP | — |
| L-137 | 137-147 | "The standard nest: … `<Abbr>_cmp_MenuHeader` fixed header … `<Abbr>_cmp_SubPageHeader`" | PARAM | "The nest is the project's screen structure (control spec). Fixed parts: hidden controls first, root `<Abbr>_conv_Screen`, overlays last. Default nest (placeholder): header, scrolling content, sections, actions." |
| L-148 | 148 | "The header stays fixed; the content container owns the page scroll." | PARAM | "When the design has fixed chrome, one content container owns the page scroll; an inner bounded region may scroll on its own." |
| L-149 | 149 | overlays are screen-level siblings after the root | KEEP | — |
| L-150 | 150-151 | min sizes 0; fixed-size child `FillPortions: 0` | KEEP | — |
| L-153 | 153 | "Content is capped at `fxAppDefaults.Layout.MaxContainerWidth` so it centres" | PARAM | "If the design caps content width, the cap is `fxAppDefaults.Layout.MaxContainerWidth`." |
| L-154 | 154-155 | spacing from tokens; `shp_Spacer` spacer | KEEP | — |
| L-159 | 159-188 | computed-height cross-axis rule | KEEP | — |
| L-194 | 194-206 | `ctxShow<Name>Modal` + details record | KEEP | — |
| L-207 | 207 | "The button rows use the library modal's shape (`Label`, `EventParameter`, `Style`, `DisplayMode`)" | PARAM | "With the library `cmp_Modal`, the rows use its shape…; a project modal declares its own row shape, with `EventParameter` from `fxEnum.ModalActions`." |
| L-231 | 231 | "use the library `cmp_Modal`, never `Confirm()`" | PARAM | As S-72. |
| L-232 | 232-234 | one show-variable per modal; `OnHidden` reset; responsive width | KEEP | — |
| L-236 | 236-268 | size the modal from its wrapper by name | KEEP | — |
| L-274 | 274-282 | bracket every load with `ctxShowLoading` | KEEP | — |
| L-288 | 288-295 | navigate explicitly; dirty guard | KEEP | — |
| L-296 | 296 | "Stay (… `Outline`) and Leave (… `Danger`)" | PARAM | "Stay and Leave, styled per the design's button roles (default: Outline / Danger)". |

### `pp-canvas/references/responsive.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| R-18 | 18-29 | `fxDesignScale` from the created layout | KEEP | — |
| R-31 | 31-49 | `fxAppScreenSize`, `Min(App.Width, App.Height)`, named formulas | KEEP | — |
| R-34 | 34 | `ScreenBreakPoints: { SM: 540 * …, MD: 1124 * … }` | PARAM | Show as the default, marked `// default; replace with the design's breakpoints`. |
| R-51 | 51-52 | "Our breakpoints are 540 / 1124 × `fxDesignScale`, everywhere" | PARAM | Heading: "One breakpoint set per app, everywhere". Body: values from the design (default 540 / 1124); every layout formula, including generated ones, reads `fxEnum.ScreenBreakPoints`. |
| R-58 | 58-67 | `Layout: { MaxContainerWidth: 720 …, MaxSummaryHeight: … 62.5, 166.5 … }` | PARAM | Keep the mechanism (each value × `fxDesignScale`, a constant may itself be responsive); replace the example with one neutral value labelled as a placeholder. |
| R-74 | 74-87 | branch-at-the-property table | KEEP | — |
| R-94 | 94-100 | master-detail on one screen | KEEP | The technique applies "when the design shows list and detail together". |
| R-107 | 107 | pass layout into components; responsive modal width | KEEP | — |
| R-113 | 113-160 | MUST one screen per purpose; release min widths; no bare numbers; no `X`/`Y` | KEEP | — |
| R-166 | 166-170 | checking it | KEEP | — |

### `pp-canvas/references/app-formulas.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| A-19 | 19-40 | no `OnStart`; template is a menu | KEEP | — |
| A-34 | 34 | "Paste the standard skeleton (… layout values the standard screens read, … menu, `fxTheme` …)" | PARAM | "…`fxTheme` filled from the project's design (or the labelled placeholder palette), layout values the project's screens read". |
| A-55 | 55 | dependency row: `scr_Splash`, `scr_Home` (and `scr_NonAuthorized`, `scr_Maintenance` …) | PARAM | Follows S-62: "the start-up outcome screens or states the design chose". |
| A-62 | 62 | "Bad: building `scr_NonAuthorized` and `scr_Maintenance` unasked" | UNSURE | Contradicts SKILL.md:62 and screens-and-layout.md:17. Keep whichever the team chooses (proposal: required states, screens only if asked or in the design). |
| A-66 | 66-82 | section order | KEEP | — |
| A-93 | 93 | `OwnerPreText: "Product of"` | PARAM | Owner credit only when the design shows one; otherwise leave out `Owner`/`OwnerPreText`. |
| A-96 | 96 | `Layout: { BadgeHeight: 20 …, MaxContainerWidth: 720 …, ModalMaxWidth: 320 …, SubPageHeaderHeight: 48 … }` | PARAM | Values from the design; the example is a labelled placeholder. |
| A-108 | 108-110 | FlowFormat `yyyy-mm-dd`; roles copied; placeholders | KEEP | — |
| A-111 | 111 | "`SubPageHeaderHeight` (48) is the height of `cmp_SubPageHeader` on every sub-page" | PARAM | "In a library project, `SubPageHeaderHeight` sizes `cmp_SubPageHeader` (no height output)." |
| A-112 | 112 | `fxSpinnerImage` → `cmp_LoadingSpinner` | KEEP | Technique (one themed spinner formula). The receiving component is the project's overlay. |
| A-123 | 123-158 | `fxConfig`, standard columns, derive once | KEEP | — |
| A-164 | 164-173 | `fxUser`, role flags, `CollectingReadOnlyTable` | KEEP | — |
| A-184 | 184-186 | `fxEnum` with `ScreenBreakPoints` 540/1124 | PARAM | Same as R-34. |
| A-199 | 199-211 | `fxMenuItems` … "`ShowColumns` passes exactly the columns its `MenuItems` input declares"; "Blank (an empty circle)" | PARAM | Keep navigation-as-data, role visibility and one source. Columns are those the project's navigation control declares (`cmp_MenuHeader`'s in a library project). Move "empty circle" and `DisplayedMenuItem` to `library-catalog.md`. |
| A-217 | 217-234 | `fxRegex`, functions, types, interpolation | KEEP | — |
| A-240 | 240-259 | app properties; display settings MUST | KEEP | — |

### `pp-canvas/references/naming.md`, `error-handling.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| N-all | 1-124 | naming | KEEP | Examples (`cmp_Modal`, `HS_cmp_MenuHeader`) are names only. |
| E-all | 1-190 | logging, `IfError`, `Notify`, validation | KEEP | — |
| E-166 | 166 | "save that same record from the confirmation modal's Confirm" | UNSURE | Confirm-before-every-submit is a UX choice that some designs drop (e.g. inline save). Method: build once, validate, save the same record. Team to decide whether the confirmation step is standard. |

### `pp-canvas/templates/App.Formulas.fx`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| F-1 | 1-6 | header: menu, not a set to copy | KEEP | Add: "`// DESIGN:` lines take their values from the project's design; the values shown are neutral placeholders." |
| F-12 | 12-15 | `Logo`, `Owner`, `OwnerPreText: "Product of"` | PARAM | `Name`/`Logo` stay. Mark `Owner`/`OwnerPreText` `// DESIGN: only if the design shows an owner credit`. |
| F-18 | 18-19 | `ShortDate: "d mmm yyyy"`, `LongDate` | PARAM | `// DESIGN:` the project's date display formats; `FlowFormat` (20) KEEP. |
| F-23 | 23 | `ConfigKey` | KEEP | — |
| F-26 | 26-32 | `MaxContainerWidth: 720`, `MenuMaxExpandedHeight: 320`, `ModalMaxWidth: 320`, `SpinnerSize: 48`, `SubPageHeaderHeight: 48`, `Splash.LogoSize: 120` | PARAM | `// DESIGN:` values. Mark `MenuMaxExpandedHeight` and `SubPageHeaderHeight` "library header only". |
| F-34 | 34-37 | Feature: `BadgeHeight`, `ListMinWidth`, `MaxDetailContainerWidth` | KEEP | Already marked as examples. |
| F-37 | 37 | `MaxSummaryHeight: If(… Desktop, 62.5, 166.5)` | REMOVE | An unexplained one-app value; no generic meaning. `responsive.md` can show a responsive constant with a neutral name. |
| F-39 | 39-44 | timeout; roles `Admin`/`Approver` | KEEP | Roles are already a TODO placeholder. |
| F-49 | 49-95 | `Strings` | KEEP | The `ScreenTitles` for FAQ/Maintenance/NonAuthorized follow the S-62 decision. |
| F-99 | 99-105 | `fxConfig`, derive-once pattern | KEEP | — |
| F-108 | 108-126 | user, role flags, `fxDesignScale`, screen size | KEEP | — |
| F-130 | 130 | `MenuNames: { Home, FAQ }` | KEEP | Data; follows the screen set. |
| F-131 | 131 | `ModalActions` | KEEP | — |
| F-134 | 134 | `ScreenBreakPoints: { SM: 540 …, MD: 1124 … }` | PARAM | `// DESIGN: breakpoints (default 540 / 1124)`. |
| F-140 | 140-148 | `fxMenuItems` with `MenuIcon: fnOverrideSVGColor(…, Neutral200)`; "Only the columns cmp_MenuHeader's MenuItems declares" | PARAM | Keep the table. Icon colour token `// DESIGN:`. Comment: "columns = those the project's navigation control declares (`cmp_MenuHeader` in a library project)". |
| F-151 | 151-152 | "Sample palette. Swap the values for the brand; keep every group and token name." | PARAM | "Placeholder palette. Keep the five groups. Token names: the project's design system's, or these defaults when it has none; a library project also carries every token the library's `AppTheme` reads." (depends on U-1) |
| F-156 | 156-184 | `Primary/PrimaryDark/Secondary/SecondaryDark/Neutral/…/Teal/Rose` ramps with hex | PARAM | Label `// PLACEHOLDER palette: replace from the project's design`. `Teal`/`Rose` → "accent / categorical tokens from the design". |
| F-186 | 186-191 | aliases `ScreenBG`, `Link`, `Email`, `Caption`, `ModalBG`, `SpinnerBG` | KEEP | Purpose aliases are method; their values are design. |
| F-194 | 194 | `FontFamily: Font.'Segoe UI'` | PARAM | `// DESIGN: font (placeholder)`. |
| F-196 | 196-205 | type sizes, `BorderRadius`, `Spacing` values | PARAM | Keep the names and the `× fxDesignScale` mechanism; values `// DESIGN:` placeholders. |
| F-206 | 206 | `PxToPtConversionFactor: 0.75` | KEEP | Platform conversion, not design. |
| F-210 | 210-216 | "Fluent UI System Icons, 20px regular" + Home/Help/Dismiss | PARAM | "The project's icon set (default: Fluent 20px regular); one placeholder fill". |
| F-218 | 218-229 | spinner: "arc in Primary100, faint ring in Neutral200" | PARAM | Keep the formula. Colours `// DESIGN:` tokens (default primary / neutral). |
| F-234 | 234-236 | `fxRegex` | KEEP | — |
| F-239 | 239-245 | screen abbreviation list | KEEP | Content follows S-62. |
| F-249 | 249-331 | types, `fnColorToHex`, `fnOverrideSVGColor`, `fnPatchError*` | KEEP | — |

### `pp-canvas/templates/App.pa.yaml`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| P-1 | 1-11 | display settings note; no `OnStart` | KEEP | — |
| P-12 | 12-16 | `StartScreen`, `ConfirmExit`, `MinScreenWidth/Height: 360` | KEEP | — |
| P-17 | 17 | `Theme: =PowerAppsTheme` | UNSURE | The modern-control theme is a design input for projects that style modern controls through the platform theme. Leave as the default unless the team wants the design to choose it. |
| P-22 | 22-37 | `OnError` | KEEP | — |

### `pp-canvas/templates/screen-skeleton.pa.yaml`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| K-1 | 1-16 | header notes (rename, `|-`, min sizes, labels, library note) | KEEP | Add the method/placeholder legend: `# DESIGN:` marks a placeholder for the project's design. |
| K-18 | 18-30 | tree: "`XX_cmp_MenuHeader` fixed header … `XX_cmp_SubPageHeader` … one library input per field" | PARAM | The tree shows slots: `XX_<header per design>` (optional), `XX_conv_Content`, sections, actions, overlays, and says which slots are design. |
| K-34 | 34-38 | `Fill: ScreenBG`; `OnVisible`; `OnHidden` reset | KEEP | — |
| K-40 | 40-95 | hidden controls (Initialize, RefreshData, NavigateDirty, Leave) | KEEP | This is the method core of the template. |
| K-84 | 84-85 | `Style: …ButtonTypes.Outline` / `.Danger` | PARAM | Library-modal row shape (L-207); `# DESIGN:` button roles. |
| K-95 | 95 | `Navigate(scr_Home, …)` as the Leave target | PARAM | `// TODO: this screen's exit target` (the target is project flow, not method). |
| K-97 | 97-108 | root `XX_conv_Screen`, fills the screen | KEEP | — |
| K-110 | 110-134 | `XX_cmp_MenuHeader` instance | PARAM | Replace with a marked slot: "`# DESIGN: header / navigation per the control spec`". Keep the library instance as the commented variant "library project", or move it to `library-catalog.md`. Keep `OnChange` navigate-or-launch as method. |
| K-136 | 136-148 | `XX_conv_Content`: fills, `LayoutOverflowY: Scroll`, `Min(Parent.Width, MaxContainerWidth)` | PARAM | Scroll ownership is a technique to keep. The width cap is `# DESIGN: optional cap`. |
| K-150 | 150-154 | content gap/padding `L` / `'2XL'` / `'3XL'` | PARAM | Token use is method; the token choice is `# DESIGN:`. |
| K-156 | 156-170 | `XX_cmp_SubPageHeader` with `ArrowLeft`, height 48 | PARAM | `# DESIGN:` sub-page title/back slot. The dirty-guard `OnSelect` (165) is KEEP. |
| K-172 | 172-194 | section: `Fill: Neutral00`, `BorderColor: Neutral40`, `BorderThickness: 1`, radius `M` | PARAM | `# DESIGN: card look (border or shadow, radius, fill)`. The computed `Height` formula (181) is KEEP. |
| K-196 | 196-218 | labels: `Semibold`, `HeadingMD`, `Neutral200` / `Neutral120`, `BodyMD` | PARAM | Token use is KEEP; the role-to-token mapping is `# DESIGN:` typography. |
| K-220 | 220-238 | actions: "Buttons sit right on desktop, stack full width on phone" | PARAM | Keep the responsive technique (direction and alignment switch on `fxIsMobileLayout`, computed height). Placement `# DESIGN:` (default: end-aligned). |
| K-241 | 241-277 | `cmp_Button` ×2, `PrimaryOutline` / `PrimaryFilled` | PARAM | `# DESIGN:` button slot (library `cmp_Button` or the project's). |
| K-278 | 278-300 | Submit: build record, validate, open confirmation | KEEP | (see U-3) |
| K-303 | 303-314 | modal wrapper `con_`, manual, full screen | KEEP | — |
| K-319 | 319-361 | `cmp_Modal` instance, `ButtonTypeStyles`, `Events`/`ButtonParam` | PARAM | `# DESIGN:` modal slot. Keep `ModalWidth` by wrapper name, `EnableClose*: false` for decisions, the `Switch` on `fxEnum.ModalActions`, and the save-then-reload logic as method. |
| K-363 | 363-374 | body label positioned from `BodyContent*` | PARAM | Library-modal-specific; goes with K-319. |
| K-377 | 377-389 | `cmp_LoadingSpinner` overlay | PARAM | `# DESIGN:` spinner overlay slot. Keep `Visible: ctxShowLoading`, full screen, last child, `fxSpinnerImage`, `SpinnerBG`. |

### `pp-canvas/templates/scr_Splash.pa.yaml`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| Q-1 | 1-9 | header notes | KEEP | — |
| Q-14 | 14 | `LoadingSpinnerColor: =fxTheme.Colors.Primary100` | PARAM | `# DESIGN:` token. |
| Q-17 | 17-61 | hidden `SS_btn_Initialize`, roles, routing | KEEP | Roles in 58 are placeholders already. |
| Q-62 | 62-78 | `SS_conv_SplashContent`: centred column, gaps | PARAM | `# DESIGN: splash layout`; keep auto-layout and full-screen. |
| Q-80 | 80-87 | logo `LogoSize` | PARAM | `# DESIGN:` include and size. |
| Q-88 | 88-100 | app name `HeadingXL`, `Semibold` | PARAM | `# DESIGN:` typography. |
| Q-102 | 102-110 | spinner image | KEEP | Technique: themed `fxSpinnerImage`, hidden when roles failed. |
| Q-112 | 112-124 | roles-failed message | KEEP | Required error state. |
| Q-125 | 125-146 | Retry `cmp_Button` | PARAM | Already noted at :6-7. Make it a `# DESIGN:` button slot like K-241. |
| Q-147 | 147-158 | `SS_lbl_Owner`: "{OwnerPreText} {Owner}" | REMOVE | An owner/credit line is branding, not method. Leave it out of the starter, or keep it as `# DESIGN: optional` if the team wants it. |

### `pp-canvas-components/SKILL.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| C-17 | 17 | "It holds every token the library's `AppTheme` expects" | PARAM | "In a library project it also holds every token the library's `AppTheme` expects." |
| C-18 | 18-23 | no colour literals; spacing/radius/type from theme; PxToPt; aliases; add a token | KEEP | — |
| C-26 | 26-35 | consuming: `AppTheme: =fxTheme`, set inputs, min sizes, follow project design, sealed | KEEP | — |
| C-38 | 38-50 | building: contract | KEEP | — |
| C-62 | 62 | "Seeing the complete `fxTheme` record" | KEEP | Say "placeholder record". |
| C-68 | 68-72 | differ rows: palette, transparent, screen-local palette, spacing tokens | KEEP | — |
| C-69 | 69 | "Badge colours … the badge itself is a pill container and label" | PARAM | "…a container and label shaped per the design (default pill)". |
| C-73 | 73 | "In a project that uses the component library, visible buttons, tabs and navigation come from it" | KEEP | Already conditional. |

### `pp-canvas-components/references/theme.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| T-3 | 3-5 | "Token names and values in the examples are illustrative … keep the shape" | KEEP | Make it consistent with T-35/T-55 (it already says names are illustrative, which the rest of the file contradicts). |
| T-22 | 22-33 | structure; × `fxDesignScale` | KEEP | — |
| T-35 | 35 | "Five groups, always these names. Library components read these paths" | KEEP | The groups are mechanism. |
| T-43 | 43 | "Brand hues also have a `Dark` ramp, `Dark10` … `Dark90`" | PARAM | "Ramp steps follow the project's design system; default vocabulary: 10–100 plus `Dark` 10–90." |
| T-55 | 55-61 | ramp table `Primary`, `Secondary`, `Neutral`, status, accents | PARAM | Retitle "Default vocabulary (projects without a design system; the team library reads these)". Keep the *roles* column (primary action, surfaces, status only, categorical). |
| T-63 | 63 | "`Neutral00` cards and surfaces, `Neutral10` page background …" | PARAM | "Which step plays which role is the design's; record it in the aliases." |
| T-65 | 65-72 | status steps 10/50/100/200 and contrast pairing | KEEP | Status-only use and a checked text-on-tint pair are method; step names follow T-55. |
| T-74 | 74-96 | MUST one `fxTheme`, passed straight; compile checklist | KEEP | Library-token sentence is conditional already. |
| T-98 | 98-111 | semantic aliases | KEEP | — |
| T-117 | 117-126 | `Font.'Segoe UI'` and the size scale | PARAM | Placeholder values; names `Body*`/`Heading*` default vocabulary. |
| T-128 | 128 | "Weight is set on the control (`FontWeight.Semibold` for headings)" | PARAM | Keep "weight on the control, not the theme"; the heading weight comes from the design. |
| T-130 | 130-132 | PxToPt conversion | KEEP | — |
| T-138 | 138-143 | radius values and uses ("`M` buttons, cards") | PARAM | Values and uses are design; keep the token names as defaults. |
| T-149 | 149-158 | spacing values and uses ("`'3XL'` page padding; the standard icon size") | PARAM | Same. |
| T-168 | 168 | "The theme has no border-width … tokens. `BorderThickness` is a literal." | UNSURE | Fine as mechanism, but a border-based card look is now a literal while a shadow-based look is a token. Leave as is unless a project's design needs border tokens. |
| T-174 | 174-305 | rules: no literals; accepted literals; spacing; fonts; PxToPt; HTML/SVG hex; status only | KEEP | — |
| T-311 | 311-330 | add a token; new status ramp; update library defaults | KEEP | — |

### `pp-canvas-components/references/library-catalog.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| G-1 | 1-11 | "In a project that uses the library, check here"; "Follow the project's design … Never assume every app uses the library" | KEEP | The framing is right. Add one line at the top: "Read only when `AGENTS.md` → Design → Component library is `yes`." |
| G-25 | 25-44 | stand-ins when the library is missing | KEEP | Conditional already. |
| G-46 | 46-67 | "You need… / Use" table | KEEP | Library-project lookup. Rows 51 (badge) and 52 (charts) are general and could move to `pp-canvas-visuals`; optional. |
| G-74 | 74 | "`cmp_Button` Every button in the app … so all buttons share one look" | PARAM | "Every visible button in a library project." |
| G-73 | 73-264 | component tables (Button … Greetings) | KEEP | An accurate description of the team library's contract, used only in library projects. |
| G-252 | 252 | "`cmp_MenuHeader` The app's main header … One per main screen." | PARAM | "When the design uses the library header: one per main screen." |
| G-294 | 294 | "`cmp_Stepper` … Use for every wizard so steps look the same across apps" | PARAM | "In a library project, wizards use `cmp_Stepper`." |
| G-324 | 324-332 | "Candidates for the library": `cmp_Attachment`, `cmp_DataTile`, `cmp_DataTileWithIcon` | REMOVE | A backlog for library maintainers, taken from specific apps. It is not a build rule. Move it to the library's own backlog. |

### `pp-canvas-components/references/component-contract.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| M-3 | 3-5 | contract, older components | KEEP | — |
| M-25 | 25-199 | sealed; naming; descriptions; `AllowCustomization`; typing; table defaults | KEEP | — |
| M-202 | 202-233 | MUST `AppTheme` default = full theme | KEEP | — |
| M-215 | 215-217 | default record with `Primary10 #…`, `Font.'Segoe UI'`, radius 4/8/16/24 | PARAM | "Copy of the project's `fxTheme` at Phone scale (the library's for library components); values shown are placeholders". |
| M-235 | 235-308 | `ComponentStyle`, `Coalesce`, grouping, sizes from tokens | KEEP | — |
| M-311 | 311-397 | outputs, enums, `_Internal`, layout positions | KEEP | — |
| M-400 | 400-524 | events, `Download`/`Launch`, parameters, actions, reset | KEEP | — |
| M-526 | 526-586 | responsive input; validation; never save | KEEP | — |
| M-589 | 589-660 | overlay contracts (spinner, alert, modal) | KEEP | Technique. The examples use library instances; add "or the project's own component with the same contract". |
| M-663 | 663-742 | consuming: `AppTheme: =fxTheme`, set inputs, enums, override via `ComponentStyle` | KEEP | — |
| M-743 | 743-760 | import from the library, copy only with a reason | KEEP | Applies in library projects. |
| M-777 | 777 | "the library already has it — check library-catalog.md first" | KEEP | Prefix "in a library project". |

### `pp-canvas-components/templates/cmp_Component.pa.yaml`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| Y-1 | 1-15 | header rules | KEEP | — |
| Y-30 | 30-80 | default `AppTheme` with the placeholder ramps and `Segoe UI` | PARAM | Comment: "paste the project's `fxTheme` here at Phone scale; values below are placeholders". |
| Y-108 | 108-136 | `ComponentStyle` defaults: `Neutral00` fill, `Neutral40` border, radius `M`, button `Primary100` / `PrimaryDark70` | PARAM | Keep the derive-from-`Self.AppTheme` mechanism; `# DESIGN:` mark the card and button look. |
| Y-181 | 181-202 | `BorderThickness: =1`, `DropShadow.None`, coalesced radius | PARAM | `# DESIGN:` card border vs shadow. |
| Y-160 | 160-280 | structure, `ComponentHeight`, events, `Coalesce` reads | KEEP | — |

### `pp-canvas-visuals/SKILL.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| V-14 | 14-29 | where the visual lives (once / component / library) | KEEP | — |
| V-32 | 32-39 | no hard-coded colours; data URI; quotes; viewBox; `With`; empty state; a11y | KEEP | — |
| V-41 | 41-42 | `fxSVG`, recolour at the point of use | KEEP | — |
| V-43 | 43 | "One icon set (Fluent UI System Icons, 20px regular, `viewBox='0 0 20 20'`)" | PARAM | "One icon set per app, from the design (default: Fluent 20px regular, fetched with the script), single placeholder fill." |
| V-44 | 44-46 | icon inputs; square icons, size "unless the design says otherwise"; tap area 44 | KEEP | — |
| V-49 | 49-53 | chart components, one per type, data in, set inputs, chrome from `AppTheme` | KEEP | — |
| V-54 | 54 | "Titles use the theme sizes (`HeadingMD`, `BodySM`) unscaled" | KEEP | Unscaled titles are the technique; the token names are defaults. |
| V-55 | 55 | "`Text(v, "[$-en-US]#,##0")`" | PARAM | "A fixed number format; the locale tag is the project's (default `en-US`)." |
| V-56 | 56-57 | bar geometry, `TopPad`, rounded-bars toggle; empty data | KEEP | — |
| V-60 | 60 | "Progress bars … rounded ends, label above" | PARAM | Keep "SVG track + clamped fill"; "ends and label position per the design (default rounded, label above)". |
| V-61 | 61 | "Progress through the steps of a form or wizard is the library's `cmp_Stepper`" | PARAM | "In a library project, `cmp_Stepper`; otherwise the project's stepper." |
| V-62 | 62 | do not show 100% until complete | KEEP | — |
| V-63 | 63 | "Status badges are a pill container (radius `Height / 2`)" | PARAM | "A container and label, shape per the design (default pill); step 10 fill and step 200 text of one status hue." |
| V-64 | 64-68 | gradients in HTML text; spinner one formula; HTML `Size` factor; measure text; replay | KEEP | — |
| V-74 | 74-85 | the ladder of rungs | KEEP | — |
| V-99 | 99 | differ row: charts | KEEP | — |
| V-100 | 100 | differ row: "pill container coloured from our status tokens" | PARAM | As V-63. |
| V-101 | 101 | differ row: progress bars "carry their label above the bar, keep rounded ends … switch to the success colour" | PARAM | Keep the reasons that are method (themeable, label at any row height, replay); drop the specific look. |
| V-102 | 102 | differ row: decorative a11y | KEEP | — |

### `pp-canvas-visuals/references/charts.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| H-20 | 20-49 | our SVG chart components; one per type; keep names | KEEP | — |
| H-53 | 53-79 | data via table inputs; literal table defaults | KEEP | — |
| H-86 | 86-90 | built-in palette `Teal100`, `Rose100`, `Primary100`, `Secondary100` | PARAM | "the project's categorical tokens, in the design's order (placeholder: …)". |
| H-100 | 100-116 | MUST series colours as hex from `fxTheme` | KEEP | — |
| H-117 | 117-143 | MUST chrome from `AppTheme`; five `ComponentStyle` colour fields | KEEP | The default tokens are overridable through `ComponentStyle`. |
| H-146 | 146-235 | `With` layers, viewBox, scaled text, unscaled titles, `Index` | KEEP | Geometry technique. |
| H-236 | 236-294 | pie and bar geometry | KEEP | — |
| H-295 | 295-313 | axis multiple of 5; label wrap | KEEP | — |
| H-317 | 317-318 | "Pie legends list every slice under the chart; bar legends sit top-right" | PARAM | "Legend placement per the design (default: pie below, bars top-right)". The geometry for placing from the right edge stays. |
| H-320 | 320-321 | text-width estimate in SVG | KEEP | — |
| H-323 | 323-334 | "`Text(row.Value, "[$-en-US]#,##0")`" | PARAM | As V-55. |
| H-336 | 336-354 | font from theme; escape `&` `<` | KEEP | — |
| H-358 | 358-380 | MUST empty state; 4.5:1 contrast | KEEP | — |
| H-383 | 383-387 | animation defaults and delays | UNSURE | Motion is a look, but it is an input (`Animate`) with a default. Fine to keep unless a design system forbids motion by default. |
| H-391 | 391-449 | screen prepares data; size from container | KEEP | — |

### `pp-canvas-visuals/references/generated-graphics.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| X-16 | 16-30 | HTML text vs Image + SVG | KEEP | — |
| X-33 | 33-86 | progress bar SVG: clamped `frac`, viewBox, `rx = barH / 2`, label above | PARAM | Keep the clamp, viewBox and structure; mark `rx`, label position and `barH` as `// DESIGN:` defaults. |
| X-36 | 36 | "Progress through the steps of a form or wizard is the library's `cmp_Stepper`" | PARAM | As V-61. |
| X-46 | 46-48 | `Neutral20` track, `Neutral140` label, complete `Success100` else `Primary100` | PARAM | Mark as default tokens; the design chooses. |
| X-87 | 87-130 | don't show 100% early; replay by comment | KEEP | — |
| X-133 | 133-160 | badge: pill `RadiusTopLeft: =Self.Height / 2`; step 10 / 200; decide status once | PARAM | Shape per the design (default pill). Keep the colour pairing, decide-once, measure-to-fit and the component enum rule. |
| X-166 | 166-197 | plain dividers; gallery-row dividers | KEEP | — |
| X-199 | 199-222 | gradients in HTML text | KEEP | Technique for when the design has a gradient; the colours are an example. |
| X-226 | 226-255 | spinner formula, overlay, splash | KEEP | — |
| X-256 | 256 | "Keep the arc in the primary token and the faint ring in a neutral token" | PARAM | "Spinner colours are theme tokens the design picks (default: primary arc, neutral ring)." |
| X-262 | 262-319 | HTML `Size` factor; measuring; inline colour | KEEP | — |

### `pp-canvas-visuals/references/svg-icons.md`, `scripts/fluent_icon.py`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| I-16 | 16-70 | data URI MUST; single quotes; `fxSVG`; name by meaning | KEEP | — |
| I-72 | 72-83 | "Use one icon set: Fluent UI System Icons, 20px regular" | PARAM | "Use one icon set per app: the design's (default Fluent 20px regular). One placeholder fill on the root, one viewBox size." |
| I-85 | 85-108 | Fluent repo + script | KEEP | The tool for the default set; prefix "When the project uses the default set". |
| I-109 | 109-224 | recolour MUST; helper functions; component conversion; icon inputs | KEEP | — |
| I-227 | 227-246 | "the standard icon size" `fxTheme.Spacing.'3XL'` | PARAM | "the design's icon size (default `'3XL'`)" (the SKILL already says "unless the design says otherwise"). |
| I-247 | 247-268 | 44px tap target; a11y | KEEP | — |
| I-269 | 269-270 | size the image control | KEEP | — |
| Z-1 | `fluent_icon.py` 1-114 | converter for Fluent icons | KEEP | A tool for the default set; neutral. |

### `templates/project/AGENTS.md`

| # | Line | Quote | Class | Proposed rewrite |
|---|---|---|---|---|
| J-7 | 7-17 | skills in use; bridge map | KEEP | — |
| J-21 | 21-29 | standing rules | KEEP | Rule 6 is right. |
| J-26 | 26 | "Follow the project's design. Use the team component library only when this project uses it (below)" | KEEP | Point to the new *Design* table. |
| J-39 | 39-40 | "Layout", "Component library" rows | KEEP | Move "Component library" into the *Design* table (section 3). |
| J-45 | 45-47 | project-specific rules | UNSURE | Nothing wrong. The gap is that there is no place for the design inputs: add the *Design* table from section 3 (about 10 lines, within the ~100 line budget). |

### UNSURE items, collected

| ID | Where | Why |
|---|---|---|
| U-1 | decision 0005, `theme.md:35-63`, `App.Formulas.fx:151` | Are the generic token names the *required* names or the *default vocabulary*? The user's instruction points to "default". Changing it changes 0005's wording, not the mechanism. |
| U-2 | `app-formulas.md:62` vs `SKILL.md:62`, `screens-and-layout.md:17` | A contradiction: are the no-access and maintenance screens built by default or only when asked? Proposal: the states are required, the screens come from the design (template as default). |
| U-3 | `error-handling.md:166`, skeleton 278-300 | Is a confirmation before every submit a team standard, or a design choice? |
| U-4 | `App.pa.yaml:17` `Theme: =PowerAppsTheme` | Should the platform theme come from the design? |
| U-5 | `theme.md:168` border literal | With a border-based card look, the border width is a literal; is that acceptable? |
| U-6 | `charts.md:383-387` animation defaults | Motion on by default. |

---

## 3. Proposed design-input contract

Keep it to one table in the project `AGENTS.md`, filled in the design phase (until `pp-design` exists, by whoever sets up the project). The control spec per screen, when there is one, refines it per screen. The standards never fill these values; they read them.

### What the project `AGENTS.md` declares (new `## Design` section, replacing the "Component library" row)

```markdown
## Design

The look of this app comes from here and from the control spec, never from the standards.
Blank = not decided: ask before building; use the standards' labelled placeholders only for a throwaway prototype.

| Input | Value |
|---|---|
| Design source | `<path to control spec / design file, or "none">` |
| Component library | `<yes / no>` (yes = team library; `ComponentLibraryUniqueName`: `<name>`) |
| Theme | `<where fxTheme values come from: design file, client design system, or "placeholder">`; token names: `<default vocabulary / client's names>` |
| Font | `<font>` |
| Icon set | `<Fluent 20px regular / other>` |
| Navigation | `<top menu header / side nav / tabs / none>`; fixed chrome: `<yes/no>` |
| Breakpoints | `<SM, MD>` (default 540 / 1124) |
| Content width cap | `<px or none>` |
| Card style | `<border / shadow / flat>`, radius token `<token>` |
| Start-up screens | `<splash content; no-access and maintenance: own screens or states>` |
| Number/date locale | `<locale tag, display date formats>` |
```

That is 11 inputs. Each one replaces a value the standards currently hard-code (rows marked PARAM above). The table adds no new rule.

### How each skill reads it

| Skill | Reads | Behaviour |
|---|---|---|
| `pp-canvas` | Design source, Navigation, Breakpoints, Content width cap, Start-up screens, locale | Before building a screen: read the table and the control spec. Fill `fxEnum.ScreenBreakPoints`, `fxAppDefaults.Layout`, `DateFormat`, the screen nest and the header slot from them. A blank input → ask. Templates: copy the method lines; fill each `# DESIGN:` line from the table. |
| `pp-canvas-components` | Component library, Theme, Font, Card style | `Component library: yes` → read `library-catalog.md` and use the library. `no` → build the project's components to the same contract. Fill `fxTheme` from the theme source; carry the library's tokens only when the library is `yes`. |
| `pp-canvas-visuals` | Theme (categorical/status tokens), Icon set, locale | Chart palette, icon set, number format and badge/progress shape come from the table; the geometry and the techniques do not change. |
| Phase skills (when they exist) | — | `pp-design` writes the table and the control spec; `pp-build` checks that it is filled before building; `pp-test` checks the app against it. |

### Template convention
In every template, mark each placeholder for the design with `# DESIGN:` (YAML) or `// DESIGN:` (Power Fx), and leave the method lines unmarked. One sentence in each template header explains the marks. That makes "what is method, what is placeholder" visible without splitting the files.

---

## 4. Order to apply the changes

1. **Team decisions first** (no file edits until settled): U-1 (token names are the default vocabulary), U-2 (states, not screens), U-3 (confirm before submit). Amend decision 0005 to match U-1.
2. **`templates/project/AGENTS.md`**: add the *Design* table (section 3). Everything else points at it.
3. **SKILL.md lines that fix a look** (they load first and survive compaction): `pp-canvas` S-62, S-72, S-77, S-103, S-108, S-121, S-124, S-125; `pp-canvas-components` C-17, C-69; `pp-canvas-visuals` V-43, V-55, V-60, V-61, V-63, V-100, V-101.
4. **References**: `screens-and-layout.md` (L-17, L-30, L-37, L-58, L-137, L-148, L-153, L-207, L-231, L-296) and resolve A-62; `responsive.md` (R-34, R-51, R-58); `app-formulas.md` (A-34, A-55, A-93, A-96, A-111, A-184, A-199); `theme.md` (T-43, T-55, T-63, T-117, T-128, T-138, T-149); `library-catalog.md` (G-1 header line, G-74, G-252, G-294; remove G-324); `component-contract.md` M-215; `charts.md` H-86, H-317, H-323; `generated-graphics.md` X-33, X-36, X-46, X-133, X-256; `svg-icons.md` I-72, I-227.
5. **Templates**, with the `# DESIGN:` convention: `screen-skeleton.pa.yaml` (header, sub-page header, card, actions, buttons, modal and spinner become marked slots; hidden controls and logic unchanged); `scr_Splash.pa.yaml` (content marked, owner line removed); `App.Formulas.fx` (theme, layout, breakpoints, menu icon colour, font, icon set and spinner colours marked; remove `MaxSummaryHeight`); `cmp_Component.pa.yaml` (default theme and card look marked).
6. **Evals**: add one prompt per change in step 3 with a project whose `AGENTS.md` declares a non-library design (for example a side nav, shadow cards, other breakpoints, no library). It passes when the output uses the declared values and none of the placeholder look. Re-run the existing evals with a library project to check nothing regressed.

# 0005 — Theme token names come from the project's design system; the component library is re-tokenised

**Status:** agreed (amended 2026-11-28)

**Decision:**
- `fxTheme` colour token names follow the **project's design-system palette, as named there**, written in `fxTheme` form (a palette step the design calls "Primary 100" becomes `Primary100`). The standard never ships a palette to copy, and a project never copies another project's palette.
- The theme loads **only the colours the app uses**. In a project that uses the team component library, the tokens the library reads count as used.
- Radius follows the project's scale (for example `S`/`M`/`L`/`XL`) plus its semantic mapping (button, component, card → a scale step).
- The mechanism is fixed: one `fxTheme` record, five groups (`Colors`, `Typography`, `BorderRadius`, `Spacing`, `Other`), no literals outside it, semantic aliases (`ScreenBG`, `Link`, `ModalBG`, …).
- The generic names (`Primary`, `Secondary` with `Dark` ramps, `Neutral`, status ramps `Success`, `Warning`, `Error`, `Info`, accent hues) are only the **example vocabulary**: the names the standard's examples use, the vocabulary for a project with no design system, and the names the team library reads.

**Why:**
- Each project has its own design system. Fixed ramp names made one design system the standard, and every app came out with that palette.
- Client-specific token names still never appear in the shared standard: they live in the project's own `fxTheme`. Generic example names keep the standard free of any client's identity.
- Loading only the colours in use keeps `App.Formulas` short and shows which colours the app really depends on.

**Consequence:** the current component library reads older token names (status ramps named by colour, brand-named hues). Its components render blank where a token is missing.
- The next version of the component library is re-tokenised to the generic names.
- Until then, a project that uses the current library adds whatever token names its library version reads to its own `fxTheme` — that stays in the project, never in this plugin.

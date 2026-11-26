# 0005 — Generic theme token names; the component library is re-tokenised

**Status:** agreed

**Decision:** `fxTheme` uses generic token names: `Primary`, `Secondary` (with `Dark` ramps), `Neutral`, status ramps `Success`, `Warning`, `Error`, `Info`, accent hues, and purpose aliases (`ScreenBG`, `Link`, `ModalBG`, …). The standard and the `App.Formulas.fx` template use only these names.

**Why:** brand- or client-specific token names leak a client's identity into a shared standard and do not survive a rebrand. Generic names describe purpose, so one standard fits every client.

**Consequence:** the current component library reads older token names (status ramps named by colour, brand-named hues). Its components render blank where a token is missing when an app passes a theme with only generic names.
- The next version of the component library is re-tokenised to the generic names.
- Until then, a project that uses the current library keeps whatever token names its library version needs in its own `fxTheme` — that stays in the project, never in this plugin.

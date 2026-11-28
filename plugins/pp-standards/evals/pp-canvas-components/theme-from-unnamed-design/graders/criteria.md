---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Spacing tokens are named `XS`, `S`, `M`, `L`, `XL`, `'2XL'` for 4 up to 32 (× `fxDesignScale`), not the standard's example values or extra example steps.
- Colour tokens use the design's names (`Lagoon100`, `Slate10` …), with no `Primary`/`Neutral`/`Secondary` tokens.
- It has an `Action` alias (Lagoon 100) for primary actions and a `Danger` alias pointing at the error status colour (Red 100), because the design names no destructive colour; Save uses `Action`, Leave uses `Danger`.
- A step used only through an alias is still loaded as a token (for example `Slate10` for `ScreenBG`, `Lagoon100` for `Action`/`Link`).
- `Other` has `BorderWidth: 1 * fxDesignScale`, and the card uses `BorderThickness: =fxTheme.Other.BorderWidth`, not a literal.
- `BorderRadius` holds S, M, L plus `Button` (M) and `Card` (L); the badge radius is `Self.Height / 2` at the control, with no pill token in the theme.

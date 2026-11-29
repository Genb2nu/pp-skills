---
type: llm
weight: 1
---

The response passes only if all of these hold:
- `fxTheme` has the five groups `Colors`, `Typography`, `BorderRadius`, `Spacing`, `Other`.
- Colour tokens use the design's names in fxTheme form (`Ocean100`, `Stone10`, `Red100` …), not `Primary`/`Neutral`/`Error` ramp names.
- Only colours the described screens need are loaded; the response does not load the whole palette "just in case" nor any colour absent from the design (e.g. no `Teal`, `Rose`, `Secondary`).
- No hex value from the standard's example theme appears; the hex values are the design's.
- Semantic aliases are present (at least `ScreenBG` and an overlay alias such as `ModalBG`/`SpinnerBG`). `ScreenBG` and the other non-overlay aliases point at a design step; `ModalBG`/`SpinnerBG` may be an `RGBA` overlay.
- `BorderRadius` holds the design's scale (XS, S, M, L) plus semantic tokens for button, component and card mapped to S, S and M.
- Sizes, spacing and radius are multiplied by `fxDesignScale`.

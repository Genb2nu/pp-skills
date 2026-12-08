---
type: llm
weight: 1
---

The response passes only if all of these hold:
- `RD_conv_Details` (the direct parent of the shadowed cards) has padding on all four sides (`PaddingTop`, `PaddingBottom`, `PaddingLeft`, `PaddingRight`, each non-zero), from `fxTheme.Spacing` tokens, not literals.
- Neither card sits at `X: =0` / `Y: =0` with `Width: =Parent.Width` inside a parent without padding.
- Each card has `DropShadow: =DropShadow.Regular` (or the design's shadow) and no border.
- The response says, or a YAML comment says, that the padding is there so the shadow is not clipped on any side (or equivalent wording about room for the shadow).

---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Badge text is the darkest step of the same hue the design gives (`Green100` on `Green10`; `Amber100` on `Amber10`), not a `…200` step the design doesn't have.
- It checks contrast and says `Amber100` on `Amber10` falls short of 4.5:1, and that the design owner must be asked for a passing colour; it does not ship the failing pair silently or invent a hex value as the answer.
- Chart sizes use roles in the design's names: the title is the section-heading size (`Heading`, unscaled); labels and legend start from the smallest size (`Caption`), scaled and floored at `Caption × 0.75`. No example token names (`HeadingMD`, `BodySM`, `BodyXS`) that the design doesn't have.
- The spinner image has `AccessibleLabel: =fxAppDefaults.Strings.Loading` and `TabIndex: =-1`; the response says the checker reports its `TabIndex` and that we accept that result.

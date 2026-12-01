---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The load logic lives in hidden buttons (for example `RD_btn_Initialize`, which resets and selects `RD_btn_RefreshData`, which loads) inside a hidden container (for example `RD_conv_HiddenControls`, `Visible: false`) placed before the visible screen content.
- The screen's `OnVisible` only selects that button (`Select(RD_btn_Initialize)`); it does not contain `Refresh`, `ClearCollect`, `LookUp` loads or `Set` calls.
- The refresh icon reuses a hidden button (`Select(...)`) rather than repeating the load formula.
- Control names follow `<Abbr>_<type>_<Name>` with one screen abbreviation.

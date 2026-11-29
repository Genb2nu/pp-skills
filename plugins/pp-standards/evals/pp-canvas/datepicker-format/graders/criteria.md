---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The date picker is the standard (built-in) date picker, not the library `cmp_Datepicker`, and does not use `fxAppDefaults.DateFormat.ShortDate` or another custom format string as its display format; it uses the closest built-in format the control offers.
- The label shows the date with `Text(<date>, fxAppDefaults.DateFormat.ShortDate)`, not a literal format string.
- The reply says that the picker and the label may show the date slightly differently, because the picker can't take the custom format.
- The date sent to the flow is `Text(<date>, fxAppDefaults.DateFormat.FlowFormat)`.
- Names follow the standard: `RE_dtp_…` for the picker, `RE_lbl_…` for the label.

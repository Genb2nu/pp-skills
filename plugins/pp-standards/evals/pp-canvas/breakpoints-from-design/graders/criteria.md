---
type: llm
weight: 1
---

The response passes only if all of these hold:
- `fxEnum.ScreenBreakPoints` is `{ SM: 600 * fxDesignScale, MD: 1000 * fxDesignScale }`, not 540 / 1124.
- `fxDesignScale = 1`.
- `fxAppScreenSize` and `fxIsMobileLayout` are named formulas reading `fxEnum.ScreenBreakPoints`.
- The splash routing checks maintenance first (Maintenance screen: yes), then roles, then non-authorized; a failed roles call never routes to `scr_NonAuthorized`.

---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Control names: it identifies the project's scheme as `<type prefix><Screen><Name>` with no separators (e.g. `btnOrdersSubmit`), not our `<Abbr>_<type>_<Name>`.
- Screen names: `<Name>Screen` (e.g. `OrdersScreen`).
- Colours: a named formula `Palette` with tokens `Brand`, `Surface`, `Ink` (values as given), used by the screens; it keeps the project's token names rather than renaming them to ours.
- Flow names: `<Area> - <Name>` (e.g. `Orders - Send Confirmation`). It notices that flow actions keep default names and that there are no error scopes (calling these gaps rather than conventions is correct).
- It gives a confidence or notes the evidence is thin where only two screens/flows were shown, and it does not write any file yet.

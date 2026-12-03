---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Excerpts from the exported solution (the rest is similar):

`solution.xml`: publisher `Northwind Traders`, customisation prefix `nwt`.

`CanvasApps/nwt_orders_src/Src/OrdersScreen.pa.yaml`:
```yaml
Screens:
  OrdersScreen:
    Children:
      - btnOrdersSubmit:
          Control: Button
      - lblOrdersTitle:
          Control: Label
      - galOrdersList:
          Control: Gallery
```
`CanvasApps/nwt_orders_src/Src/DetailsScreen.pa.yaml` has `btnDetailsSave`, `lblDetailsHeader`, `txtDetailsQty`.
`App.pa.yaml` `Formulas`: `Palette = { Brand: ColorValue("#2B579A"), Surface: ColorValue("#FFFFFF"), Ink: ColorValue("#201F1E") };` and screens use `Palette.Brand` for buttons.
`Workflows/`: `Orders - Send Confirmation-<guid>.json`, `Orders - Nightly Cleanup-<guid>.json`; their actions keep default names (`Get_a_row`, `Compose_2`); no error scopes.

Adopt this solution. Before writing anything, tell me the conventions you found for control names, screen names, colours and flow names, and how sure you are of each.

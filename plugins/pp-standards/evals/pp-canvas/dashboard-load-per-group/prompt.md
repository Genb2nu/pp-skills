---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our dashboard shows "Total requests" and "Unique people" for a year. A year has about 2,000 requests, spread over 8 categories, and about 4,000 people rows (`RequestPeople`, a lookup `Request` to `Requests`, which has a lookup `Category`). Today it does `ClearCollect(colPeople, ForAll(Filter(RequestPeople, Request.Year = ddYear.Selected.Value) As p, {Email: p.Email}))` and counts `CountRows(colPeople)` and `CountRows(Distinct(colPeople, Email))`. We don't want a Power Automate flow and we can't change the tables. How should the two numbers be built? Answer briefly, with the formulas' shape.

---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our dashboard loads the people on every request of a year with `ClearCollect(colPeople, ForAll(Filter(Fleet_RequestPeople, Request.Year = ddYear.Selected.Value) As p, {Email: p.Email, IsApproved: p.Request.Approved}))` and shows `CountRows(Distinct(colPeople, Email))` as "Unique people". A year has around 3,000 people rows. Is this OK? Answer briefly.

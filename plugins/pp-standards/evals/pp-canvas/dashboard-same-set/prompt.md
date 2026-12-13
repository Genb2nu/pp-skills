---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our dashboard has a tile "Total requests" = `CountRows(colRequests)` and a bar chart "Requests by department" built from `GroupBy(colRequestPeople, Department, …)` (the people on each request; individual requests have no people rows). Users say the bars never add up to the tile. What's wrong and what should we change? Answer briefly.

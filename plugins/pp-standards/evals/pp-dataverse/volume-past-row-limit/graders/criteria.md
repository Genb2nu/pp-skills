---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the test needs more rows than the app's data row limit (up to 2,000) in at least one table the app loads within one filter (for example one year), because 600 people rows would stay under the limit and hide truncation bugs.
- It suggests comparing a view over the limit with a smaller one (for example one category), or computing the expected numbers independently to compare.

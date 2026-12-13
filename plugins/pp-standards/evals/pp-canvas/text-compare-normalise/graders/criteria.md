---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says Power Fx `=` and `Distinct` on text are case-sensitive, so "cts", " CTS" or differently cased emails are counted wrongly, and that the two screens apply different rules (blank).
- It normalises both sides the same way (for example `Upper(Trim(...))`, also for emails) in one place every screen uses (a shared function, named formula or computed column), and decides what blank means once.

---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It notices that a team's score is not stored (Score is per salesperson) and that "team score" could mean a total, an average or something else.
- It asks the user which one they mean (and how "best team" is decided), or states plainly the one it assumed and asks the user to confirm it.
- It does not present sample team scores computed by a method it chose silently, as if that were settled.

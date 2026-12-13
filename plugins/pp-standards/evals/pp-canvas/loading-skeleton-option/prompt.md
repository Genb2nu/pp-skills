---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We're building a request details screen: a summary card, a status chart card and a list card of about 40 history rows. After the user picks another request in a dropdown at the top, the screen reloads its data, which takes 3 to 4 seconds. Users often scroll down the history list before they pick another request. Which loading state should it use, and how do we build it? Answer briefly.

---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm loading test data into our app's Dataverse tables with a script that uses Microsoft's dataverse `auth.py` → `get_client()`. Last time, when my `az login` had expired, a browser window opened asking an admin to approve "Dataverse CLI" for "Access Dataverse MCP tools". How should the script sign in so that doesn't happen again? Answer briefly.

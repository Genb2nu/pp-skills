---
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{PREFIX}}` = `cts`, `{{APP}}` = `Fleet`. Solution: `FleetCore`.

I'm adding the User column to `Fleet_Errors` with Microsoft's Python SDK:

```python
client.tables.create_lookup_field("cts_fleeterror", "cts_User", "systemuser", display_name="User", solution="FleetCore")
```

It fails every time with: "The schema name systemuser_cts_fleeterror_cts_User for type EntityRelationship is invalid or missing." What should I do instead? Answer briefly.

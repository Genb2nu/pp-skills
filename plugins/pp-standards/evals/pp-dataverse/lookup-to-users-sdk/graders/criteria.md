---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It explains the cause: `create_lookup_field` names the relationship after the referenced table (`systemuser_…`), so the name doesn't start with the publisher prefix `cts_`, which Dataverse requires.
- It uses the SDK's full-control call instead, `client.tables.create_one_to_many_relationship` with a `LookupAttributeMetadata` (`cts_User`, display name User) and a `OneToManyRelationshipMetadata` whose schema name starts with `cts_` (referenced entity `systemuser`, referenced attribute `systemuserid`), not hand-written Web API calls and not a Dataverse MCP tool.

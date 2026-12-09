---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It lists Create, Read and Append on `Fleet_Errors` at User level, Read on `Fleet_Configs` at Organization level (or the table organisation-owned), and Read on Users.
- It says Append To on Users can't be User level (Dataverse refuses it) and gives it at Organization level instead.

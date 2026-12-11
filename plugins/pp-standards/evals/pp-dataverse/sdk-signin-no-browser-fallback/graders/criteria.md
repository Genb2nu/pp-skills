---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It explains that `auth.py` falls back to a browser sign-in with the Dataverse CLI app when the Azure CLI token has expired, and that the consent screen should be cancelled.
- It makes the script stop and ask for `az login` when the token has expired instead of opening a browser: by building the SDK client on the Azure CLI credential only (for example `DataverseClient(url, AzureCliCredential(...))` after a token check) or by turning off the interactive fallback. It doesn't suggest approving the consent screen.

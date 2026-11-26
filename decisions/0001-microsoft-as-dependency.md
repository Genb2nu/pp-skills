# 0001 — Microsoft's skills are a dependency, never a fork

**Status:** agreed

**Decision:** Install Microsoft's `power-platform-skills` (which includes `dataverse`, sourced from `microsoft/Dataverse-skills`) next to our marketplace and leave it untouched.

**Why:** Microsoft updates those skills weekly. A copy would go stale. Microsoft provides the **capability** (how to build, what is possible, real controls, MCP tools); we provide the **preference** (how our team builds it).

**Consequences:**
- Never write what Power Platform can or can't do. Link to Microsoft's docs instead.
- Where we deliberately differ from a Microsoft skill, name Microsoft's statement and reconcile it in our skill's "Where we differ" section, and in the project `AGENTS.md`: "our rule wins".
- Re-run our evals after Microsoft plugin updates.

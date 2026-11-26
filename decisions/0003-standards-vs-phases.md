# 0003 — Standards in one place, phases hold only steps

**Status:** agreed

**Decision:**
- `pp-standards` holds what good looks like for each product (canvas, flows, Dataverse, ALM, review). It is always enabled and every phase uses it.
- `pp-plan`, `pp-design`, `pp-build`, `pp-test` hold only the procedure for their phase, never product rules.
- Phases hand over **files** in the client project: requirements → HLD + control spec → built solution → test results. A file is the only link between phases.
- Deployment is handled by Power Platform Pipelines and is out of scope.

**Why:** One source of truth per rule; each phase can be tested on its own and used from any tool.

**Consequences:** Create a phase plugin only when it has real content. Empty skills are not allowed.

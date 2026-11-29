# 0008 — Flow standards: what is a rule and what is still open

**Status:** agreed (scope); the open items are open

**Decision:** `pp-flows` holds only what the canvas standard and the project standing rules already depend on, and what the team has verified: flow names with the organisation code and a category, the `error_message` contract for flows a canvas app calls, logging every flow failure to the shared error log table, the roles flow contract, dates as text, and slow work as a job row. Microsoft's `power-automate` plugin covers the rest (triggers, actions, connections, validation, diagnosis), and we do not restate it.

**Why:** the repo had no verified source for naming of actions and variables, the catch structure, connection reference conventions or the job table. Under decision 0006 and `CONTRIBUTING.md` those wait for a shipped solution or a team agreement. The skill lists them under *No standard yet* so an agent says so instead of inventing a rule.

**Open** (each becomes a rule, with an eval, once confirmed):
- Action, variable and scope names; whether the canvas prefixes (`gbl`, `ctx`) carry over.
- The catch structure: scope layout, which run states trigger it, how the failed action's message is read.
- Connection references in solutions: names, owner, and whether flows always use them.
- The job table (columns, statuses, trigger, retries, what counts as slow).
- Flow categories besides `Util`.
- Whether a flow failure should be logged by both the flow and the app (today both are specified).
- Which log columns a flow fills besides Error Message, Error Trace, Function, Location and Source Type, and how it gets the user.
- What the data outputs hold when `error_message` is set.

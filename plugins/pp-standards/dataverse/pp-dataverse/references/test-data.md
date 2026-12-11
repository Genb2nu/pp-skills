# Inserting test data

How our team loads test data into an app's tables for a volume or end-to-end test. Microsoft's `dv-data` covers the calls; this file is what we add. Tools: the Python SDK only (*Building with Microsoft's tools* in `SKILL.md`), never the Dataverse MCP server.

## Contents
- Check what fires before you insert
- Mark every row and keep the ids
- Insert in batches, parents first
- Make the data visible to the app
- Know the expected numbers before you look at the screen
- Load more rows than the app's row limit

### Check what fires before you insert
Before the first insert, list every cloud flow, business rule and plug-in that triggers on create or update of each table you will fill (the solution's `Workflows/` and the trigger's `filterexpression`). Wherever a column's **default** value starts one (an AI prompt per row, an email, a job), send that column explicitly with a value that doesn't. Never insert rows into job, notification or error tables for a test; they exist to start flows. Ask before changing a parent's status when a flow listens to that status.

Why: a default fires on every inserted row. 600 rows whose AI status defaults to Pending start 600 AI prompts (credits); a notification row sends a real email when no test address is configured.

Good: `"<prefix>_aievaluationstatus": 3` (Success) on every criteria row, then checking afterwards that all rows still show 3 and no job, notification or error rows appeared.

Bad: inserting with the defaults and reading the run history afterwards.

### Mark every row and keep the ids
Give every test row a marker in its name or id (for example `ZZTEST …`, `ZZTEST-<code>-NNN`), write every created id to a file outside the repo, and record any parent row you changed (status before and after). Keep test data in the client's folder, never in the repo.

Why: test rows sit next to real data in a shared environment; the id file is the only safe way to remove them later, children first. A delete filtered on a name prefix can catch real rows someone else named the same way, and misses children whose names don't carry the marker.

Bad: "clean up later with a bulk delete on names starting with TEST-".

### Insert in batches, parents first
Use the SDK's `client.records.create(<table>, [<row>, …])` with up to 100 rows per call (it uses `CreateMultiple` and returns the ids in order). Insert parents before children and bind lookups by the lookup's schema name: `"<SchemaName>@odata.bind": "/<entity set>(<id>)"`. Probe one batch of two rows first (check the binds and the computed columns), then delete the probe.

After children that feed a rollup column, recalculate the rollup for each parent (`CalculateRollupField`, our own Web API call: the SDK has no route), or the app shows stale averages until the system job runs.

Why: one call per row is slow; a wrong bind name or a lowercase navigation name fails the whole batch.

### Make the data visible to the app
Before choosing statuses for the test data, read the app's own filters (which statuses, dates or roles each list and dropdown shows) and pick values the app displays for the test user. Read the **saved** app source, not an older copy: the filters may have changed.

Why: data the app filters out tests nothing; in our build, test data under a parent in a status the dropdown hid was invisible in every screen.

### Know the expected numbers before you look at the screen
Compute every number a dashboard should show straight from the tables with a script, once with the app's own formula logic and once by what the label says. Then read the screen. A screen number that matches the app's logic but not the label is a formula bug; one that matches neither is a loading or delegation problem.

Why: without an independent count, a wrong tile looks plausible; with both counts, the cause is clear.

### Load more rows than the app's row limit
For a volume test, give at least one table the app loads more rows than the app's data row limit (2,000 at most; check the app's setting), within one filter the app uses (one cycle, one category), and compare that view with a smaller one (a single category).

Why: below the limit, a screen that loads rows into the app counts correctly and its truncation bug stays hidden. In our build the first run (561 child rows) showed every number right; with 2,156 rows the same screen kept exactly 2,000 and undercounted, while the single-category view stayed exact.

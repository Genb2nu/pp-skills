# Dashboards and long lists

How our team builds the numbers on a dashboard and the lists that can grow long. Microsoft's `canvas-app` skill covers the controls and delegation; this file is what we add. Charts themselves: `pp-canvas-visuals`.

## Contents
- A number never comes from a table loaded into the app when the table can pass the row limit
- Every number counts from the same set, or says what it counts
- A percentage divides by what its label names
- Compare free text after normalising it
- A refresh reloads every source the numbers use
- A long list shows its scrollbar and its size

### A number never comes from a table loaded into the app when the table can pass the row limit
`ForAll(<Dataverse table or Filter>)`, `ClearCollect`/`Collect` from a table, and any non-delegable query bring back at most the app's data row limit (500 by default, 2,000 at most), silently, however many rows match. A dashboard number that counts or de-duplicates rows loaded this way is wrong as soon as the rows pass the limit. Count on the server instead: a flow or an aggregate query returns the numbers, or summary columns on the parent rows keep the app down to one row per parent. If a load can't avoid it, load in parts that each stay under the limit (per category) and show a warning when any part returns exactly the limit.

Why: in our build the dashboard loaded child rows with `ForAll(Filter(<child table>, …))`. With 2,156 matching rows it kept exactly 2,000: unique people 1,657 instead of 1,790, winners 260 instead of 284, while one category (616 rows) was exact. In a larger environment the whole showed fewer winners than one of its categories (40 against 61). Nothing on screen warned.

Good: `fnGetDashboardStats.Run(<cycle>, <category>)` (a flow returning the counts as JSON), or `CountRows` on a delegable filter for a plain count.

Bad: `ClearCollect(colMembers, ForAll(Filter(Members, Parent.Cycle = x) As m, {…}))` and `CountRows(Distinct(colMembers, Email))` on a table that grows with the data.

### Every number counts from the same set, or says what it counts
Tiles, charts and tables on one dashboard count the same records under the same filters. When a chart or table can only count part of them (for example only records that have child rows), its title or a note says so, or it adds a bar for the rest, so the parts add up to the tile.

Why: a user compares the chart with the tile above it. In our build a chart built from child rows (the people on each request) left out every parent without children (single-person requests): the tile said 145, the chart added up to 63, and nothing on the page explained the gap.

Good: `Requests by department (team requests only)`, or an extra "Single-person" bar so the bars add up to the total tile.

Bad: a tile built from the parent table and a chart built from a child table, both titled "Requests".

### A percentage divides by what its label names
Compute each percentage once, in the data, next to the counts it uses (`ReqPct = Requests / TotalRequests`, `ApprovedPct = Approved / TotalApproved`), and bind the label to that field. Never rebuild the division in the label with a different total.

Why: in our build the column "% of approved requests" divided approved counts by all requests (2.1% where 14.3% was right), while the correct field sat unused in the collection.

Good: `Text(Round(ThisItem.ApprovedPct * 100, 1)) & "%"` where `ApprovedPct` was computed with the total of approved requests.

Bad: `ThisItem.Approved / ctxTotalRequests` in a column headed "% of approved".

### Compare free text after normalising it
Power Fx `=` and `Distinct` on text are case-sensitive. Before counting or matching free-text values people type (agency, email, category), normalise both sides the same way everywhere: `Upper(Trim(<value>))`, and decide what blank means. Use one named formula or function for the rule so every screen applies it.

Why: in our build "ORG" and "org" (the organisation's own code typed two ways) counted as different agencies, and the same email in two cases counted as two people (433 unique instead of 449); another screen treated blank as the organisation's code and the dashboard didn't.

Good: `fnIsHomeAgency(scpAgency: Text): Boolean = IsBlank(scpAgency) || Upper(Trim(scpAgency)) = "{{ORG}}";` used by every count.

Bad: `Filter(colMembers, Agency = "{{ORG}}")` on one screen and `Upper(Agency) = "{{ORG}}"` on another.

### A refresh reloads every source the numbers use
A dashboard's refresh (button, `OnVisible`, filter change) refreshes every table its collections read, not only the main ones.

Why: a refresh that reloads the parent and evaluation tables but not the child and lookup tables (members, functions) shows new totals next to old breakdowns.

### A long list shows its scrollbar and its size
A gallery or table that can hold more than a screenful keeps its scrollbar visible (`ShowScrollbar: =true`), shows how many rows it holds (`Members (150)`), and is the only thing that scrolls in its area: give it a fixed height in a screen that doesn't scroll, or let the screen scroll and show the rows without an inner scroll. Offer search on its visible columns.

Why: in our build a 150-row team table with a hidden scrollbar, nested inside a scrolling page, took about 8 seconds of wheel scrolling to reach the last row, with no sign of how many rows there were.

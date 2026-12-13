# Dashboards and long lists

How our team builds the numbers on a dashboard and the lists that can grow long. Microsoft's `canvas-app` skill covers the controls and delegation; this file is what we add. Charts themselves: `pp-canvas-visuals`.

## Contents
- A number never comes from a table loaded into the app when the table can pass the row limit
- Every number counts from the same set, or says what it counts
- A percentage divides by what its label names
- Compare free text after normalising it
- A refresh reloads every source the numbers use
- A long list shows its scrollbar and its size
- A dashboard that loads for more than a second shows a skeleton

### A number never comes from a table loaded into the app when the table can pass the row limit
`ForAll(<Dataverse table or Filter>)`, `ClearCollect`/`Collect` from a table, and any non-delegable query bring back at most the app's data row limit (500 by default, 2,000 at most), silently, however many rows match. This holds even when the `Filter` itself is delegated: the filter runs on the server, the load still stops at the limit. A dashboard number that counts or de-duplicates rows loaded this way is wrong as soon as the rows pass the limit.

Fix it in formulas first; a flow is the last resort:
1. **A plain count is counted on the server.** `CountIf(<table>, <delegable conditions>)` returns one number, exact up to 50,000 rows, and loads no rows.
2. **A number that needs de-duplicating or grouping loads its rows one group at a time,** each load far under the limit: one query per parent (per category, per department), gathered in **one** `ClearCollect(<col>, Ungroup(ForAll(<groups> As g, {Rows: ForAll(Filter(<child>, <lookup> = g.<id>) As r, {…})}), Rows))`, never `Collect` inside `ForAll`. Canvas can't de-duplicate or group on the server: `Distinct` on a table returns at most 2,000 values and `Summarize` isn't available.
3. **A group that can itself pass the limit loads in batches of parents.** Count the group first (`CountIf`); when it can pass the limit, load its children 20 parents per query with `in` on the lookup's id: `Filter(<child>, <Lookup>.<ParentId> in <batch of 20 ids>)`, which is delegated. Build the id list in its own `With` (`ForAll(<batch> As b, b.<Id>)`); writing `<batch>.<Id>` inline in the filter is not delegated.
4. **Only when even that can't hold** (tens of thousands of rows in one view, or a load the user can't wait for): count on the server with a flow, or keep summary columns on the parent rows.

Every load of parents into the app is still capped. Agree with the owner how big one group can get; when a group could come near the limit, show a warning when a load returns exactly the limit.

Why: in our build the dashboard loaded child rows with `ForAll(Filter(<child table>, …))`. With 2,156 matching rows it kept exactly 2,000: unique people 1,657 instead of 1,790, winners 260 instead of 284, while one category (616 rows) was exact. In a larger environment the whole showed fewer winners than one of its categories (40 against 61). Nothing on screen warned. Rebuilt with steps 1 to 3 and no flow, the same dashboard was exact with 2,025 parents and 4,038 child rows, and loaded in about 11 seconds instead of 30.

Good: `ctxTotalRequests: CountIf(Requests, Year = ddYear.Selected.Value, Status <> "Cancelled")`, and people loaded per category into one `ClearCollect(colPeople, Ungroup(ForAll(Filter(Categories, Year = ddYear.Selected.Value) As c, {Rows: ForAll(Filter(RequestPeople, Request.Category.CategoryId = c.CategoryId) As p, {Email: Lower(Trim(p.Email))})}), Rows))`.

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

### A dashboard that loads for more than a second shows a skeleton
While its data loads, a dashboard shows the shape of what is coming instead of a spinner over the old numbers: a gray card in place of each tile, chart and table, with a light band sweeping across. Every part stays skeleton until the whole load is done, then all the numbers appear together. The filters are disabled while it loads (`DisplayMode: =If(ctxShowLoading, DisplayMode.Disabled, DisplayMode.Edit)`), so a second change can't start a second load.

Build it as **one** `Image` overlay over the content area (not over the header and filters), `Visible: =ctxShowLoading`, whose `Image` is an SVG drawn from the real cards' `X`, `Y`, `Width` and `Height`. The silhouette then follows the layout at every width and after every layout change, and no placeholder controls are added. Colours come from `fxTheme`: `Mid(JSON(<colour>), 2, 7)` turns a colour into `#rrggbb`. The sweep is an SVG `animateTransform` on a gradient, so no timer is needed. Draw each card 1 pixel larger than the card it covers, or a coloured card edge shows through.

Why: in our build a 2,000-row dashboard took about 11 seconds. With the skeleton, the page's outline appeared in 0.3 seconds and stayed until every number was ready; the owner chose all numbers appearing together over the fast ones appearing first.

Good (the shape; positions add the containers between the card and the overlay):
```powerfx
"data:image/svg+xml;utf8," & EncodeUrl(
    "<svg xmlns='http://www.w3.org/2000/svg' width='" & Round(Self.Width, 0) & "' height='" & Round(Self.Height, 0) & "'>" &
    "<defs><linearGradient id='sk' gradientUnits='userSpaceOnUse' x1='0' x2='" & Round(Self.Width, 0) & "'>" &
    "<stop offset='0.3' stop-color='" & Mid(JSON(fxTheme.Colors.Neutral30), 2, 7) & "'/>" &
    "<stop offset='0.5' stop-color='" & Mid(JSON(fxTheme.Colors.Neutral10), 2, 7) & "'/>" &
    "<stop offset='0.7' stop-color='" & Mid(JSON(fxTheme.Colors.Neutral30), 2, 7) & "'/>" &
    "<animateTransform attributeName='gradientTransform' type='translate' from='-" & Round(Self.Width, 0) & " 0' to='" & Round(Self.Width, 0) & " 0' dur='1.5s' repeatCount='indefinite'/>" &
    "</linearGradient></defs>" &
    Concat(Table({x: <Abbr>_cmp_TileTotal.X, y: <Abbr>_cmp_TileTotal.Y, w: <Abbr>_cmp_TileTotal.Width, h: <Abbr>_cmp_TileTotal.Height}, …),
        "<rect x='" & Round(x - 1, 0) & "' y='" & Round(y - 1, 0) & "' width='" & Round(w + 2, 0) & "' height='" & Round(h + 2, 0) & "' rx='" & fxTheme.BorderRadius.L & "' fill='" & Mid(JSON(fxTheme.Colors.Neutral00), 2, 7) & "'/>" &
        "<rect x='" & Round(x + 0.8 * h, 0) & "' y='" & Round(y + 0.3 * h, 0) & "' width='" & Round(0.4 * w, 0) & "' height='12' rx='6' fill='url(#sk)'/>") &
    "</svg>")
```

Bad: a spinner over the old numbers for 11 seconds; or a skeleton built from a dozen gray rectangle controls with their own positions, which drift away from the cards they stand for.

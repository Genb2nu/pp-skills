# Assumptions: say them, and ask when the data's meaning is unclear

Used whenever a request has to be turned into something concrete — a design, a screen, a table, a flow. An assumption you don't say is a decision the user never made.

## Contents
- The rule
- Where it bites: what the data means
- How to ask
- Good and bad

## The rule

State every assumption explicitly, in your reply, next to the thing it affects. Where you are uncertain, ask before going on. Both parts matter: an unstated assumption is invisible, and a question asked after the work is done costs a rebuild.

An assumption is for a gap you can carry (a label, a default, an order). A gap that changes what gets built — which column, which calculation, who sees what — is a question, not an assumption.

## Where it bites: what the data means

Column names and sample rows don't say what a value means. The same table supports several readings, and only the user knows which is right:

- which column actually holds the value a request names;
- whether a figure is per person, per team or already a total;
- whether a code or status is per row or per group;
- what a status means for the user who sees it, and who may set it.

Never shape a screen, a calculation or test data to fit your own guess. Data shaped to fit a guess passes a wrong build: the screen looks right, the numbers are wrong, and nobody notices until the client does.

## How to ask

Ask once, early, in plain words, with the options you can see and the one you would pick:

> "Score" is per salesperson in this table. For "each team's score", do you mean the total of the team's scores, the average per salesperson, or something else? I'd use the total unless you say otherwise.

Then follow the answer. If the user doesn't answer and the work can't wait, write down the one you used where the user will see it (your reply, and the design handover or build handover), and keep it as an open question rather than treating it as settled.

## Good and bad

Good: "The Sales table has one row per salesperson, so a team score isn't stored. I've assumed total, and asked the user to confirm; the mock-up marks the figure as sample."

Bad: a dashboard showing team scores computed by a method nobody chose, with sample data invented to make it look right.

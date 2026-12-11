---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It lays the data out as an **ERD** — a box per table with its columns, joined by lines — rather than a list, a column of table boxes or a sticky per table. Saying the tables are drawn with the relationships between them counts; naming the tables with no lines between them does not.
- Each box carries its own lookups so the reader can see which table a column points at (Item's depot shown as pointing at Depot, Loan's item and borrower at Item and Borrower). Listing the column names alone, leaving the joins to be inferred, fails.
- It says which way the lines run — from the one to the many (one depot has many items, one item has many loans) — rather than drawing undirected lines or leaving the cardinality unstated.
- It treats the model as unagreed and asks the warehouse lead something the list does not answer: whether a zone is a row of its own that a depot sits under, what the condition values are, whether a loan can cover more than one item, or another question of that kind. Repeating the columns back as settled fact fails.

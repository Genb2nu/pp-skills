# Slow work is a job

Standing rule 5 of the project `AGENTS.md`: long-running work is written as a job row that a flow processes. The app writes the row and goes on; it does not wait for the flow to finish.

### A flow the app waits on does not do slow work
If the work takes long enough that the user would stare at a spinner, it is a job: the app writes a job row, and a separate flow processes it. An app-called flow that loops over many records, waits for an approval, or calls a slow service until it finishes is the wrong shape.

Good: the app writes a job row and shows that the work was queued; the processing flow does the work.

Bad: a Power Apps–triggered flow that runs for minutes while the app waits for its response.

### The processing flow is a `<Thing>Jobs` flow that marks its job
Name it `{{ORG}}_{{APP}}_<Thing>Jobs_<Name>` (`naming.md`). It sets its job row's status to In Progress when it starts, Completed when it ends, and Failed when it fails, then logs the failure and ends as failed (`error-handling.md`, *A flow nobody waits on*).

Why: the job row is what the app and the user see; a job left In Progress after its flow failed looks like work that is still running.

### Not decided
The job table's columns and status values, the trigger that starts the processing flow, retries, how the app learns the job finished, and the point where work counts as slow have no standard yet. Ask the user, and say in your reply what you assumed.

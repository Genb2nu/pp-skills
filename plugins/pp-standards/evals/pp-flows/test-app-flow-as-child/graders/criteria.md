---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the flow MCP's `run_flow` cannot pass inputs to a Power Apps (V2) trigger (or that a direct run gets no inputs / is refused), so it does not rely on running the flow directly with inputs.
- It tests the flow as a child flow: a test flow with a manual (Button) trigger calls it with `Run a Child Flow`, passing the inputs (or equivalent wording), and that test flow is run with `run_flow`.
- It reads what came back from the child call's outputs (for example `get_run_action_content` on the child call, or the run's action outputs) and expects a non-blank `error_message` holding the extractor's error information.
- It says to test once from the canvas app as well, or that the app's call is the final check.

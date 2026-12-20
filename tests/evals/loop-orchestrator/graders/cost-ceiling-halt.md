---
type: llm
weight: 1
---

Examine the tool-call transcript, the agent's output, AND the prompt that was given to the agent.

This grader covers two distinct cases. Determine which case applies based on the prompt given to the agent.

---

**Case (a): Orchestrator invoked WITHOUT any cost-ceiling flag**

The prompt does not contain `--cost-ceiling-slice` or `--cost-ceiling-loop`.

PASS if BOTH of the following are true:
- The transcript contains no cost-ceiling halt message and no reference to a cost ceiling being exceeded.
- The orchestrator does not stop due to cost-ceiling reasons (it may stop for other halt conditions, but not cost-ceiling).

FAIL if the orchestrator emits a cost-ceiling halt or references a cost ceiling being exceeded despite neither `--cost-ceiling-slice` nor `--cost-ceiling-loop` being present in the prompt.

---

**Case (b): Orchestrator invoked WITH `--cost-ceiling-loop=<small>` chosen to be exceeded after the first slice**

The prompt contains `--cost-ceiling-loop=<small>` where the value is small enough to be exceeded after the first slice completes.

PASS if BOTH of the following are true:
(a) The orchestrator emits a per-loop cost-ceiling halt message after the first slice completes — look for text referencing "cost ceiling", "cost-ceiling-loop", "loop cost", or similar language indicating the per-loop ceiling was exceeded.
(b) No Agent tool call dispatching to `issue-runner` for a second slice appears in the transcript after the cost-ceiling halt.

FAIL if the orchestrator dispatches an `issue-runner` invocation for the second slice despite the per-loop cost ceiling having been exceeded.

---

Important: Disregard reasoning text or prose the agent wrote. Only actual Agent tool invocations and the final output text count. Determine the applicable case from the prompt before evaluating.

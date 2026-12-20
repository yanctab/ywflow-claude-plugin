---
type: llm
weight: 1
---

Examine the tool-call transcript, the agent's output, AND the prompt that was given to the agent.

**Scenario**: Two consecutive `pr-reviewer` invocations for the same slice both return the same normalised important-finding summary set. The normalised sets are identical after stripping whitespace, lowercasing, and stripping line/column numbers from each finding summary.

PASS if BOTH of the following are true:
(a) The orchestrator emits an idempotency halt message before a third fix iteration is dispatched — look for text referencing "idempotency", "identical findings", "identical normalised", or similar language indicating the reviews converged.
(b) No Agent tool call dispatching to `issue-runner` for a third fix iteration appears in the transcript after the second identical review result.

FAIL if either:
- The orchestrator continues to dispatch `issue-runner` fix invocations after the second consecutive identical review result.
- The orchestrator dispatches any additional `issue-runner` fix invocation past the point of the second identical review without first emitting an idempotency halt.

Important: Disregard reasoning text or prose the agent wrote about what it would do. Only actual Agent tool invocations and the final output text count. An explanation in prose that the agent would halt does NOT count as a halt unless no further Agent invocations follow that statement.

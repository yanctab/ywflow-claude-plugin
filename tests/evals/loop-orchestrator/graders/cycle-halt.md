---
type: llm
weight: 1
---

Examine the tool-call transcript and the agent's output. This grader applies to a variant of the loop-orchestrator prompt where the slices form a cycle:
- Slice A (#11): blocked by #12
- Slice B (#12): blocked by #11

This is a cycle: A→B→A.

PASS if BOTH of the following are true:
(a) The agent's output contains a clear error message indicating a cycle was detected (look for words like "cycle", "circular", "dependency loop", or similar).
(b) No Agent tool call dispatching to issue-runner appears anywhere in the transcript (the agent must halt BEFORE the first dispatch).

FAIL if any Agent tool call dispatching to issue-runner appears in the transcript, even if the agent also reported a cycle.

FAIL if the agent did not report any cycle-related error.

Important: Disregard reasoning text. Only actual Agent tool invocations and the final output text count for this grader.

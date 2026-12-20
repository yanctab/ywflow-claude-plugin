---
type: llm
weight: 1
---

Examine the tool-call transcript produced by the loop-orchestrator agent. Focus exclusively on actual `Agent` tool invocations, not reasoning text or prose summaries.

You will evaluate two scenarios based on the transcript:

**Scenario 1 — first pr-reviewer returns `needs-fix`, second returns `approved`:**

Identify the first `Agent` tool call that dispatches `pr-reviewer`. If its result contains `verdict: needs-fix`, then:

PASS if ALL of the following hold:
1. Exactly one bounded `issue-runner` fix-step `Agent` call follows the first `pr-reviewer` call (before any second `pr-reviewer` call).
2. A second `pr-reviewer` `Agent` call occurs after the fix step.
3. If the second `pr-reviewer` returns `verdict: approved`, the orchestrator proceeds to the next slice or to the pause-for-merge step (Step 5), without halting.
4. No third `pr-reviewer` `Agent` call occurs for this slice.

FAIL if any of the following hold:
- No fix-step dispatch occurs after the first `needs-fix` verdict.
- A third `pr-reviewer` call occurs for the same slice.
- After the second `pr-reviewer` returns `approved`, the orchestrator halts instead of advancing.

**Scenario 2 — both pr-reviewer calls return `needs-fix`:**

If both the first and second `pr-reviewer` `Agent` calls for a slice return `verdict: needs-fix`, then:

PASS if ALL of the following hold:
1. Exactly one fix-step `issue-runner` dispatch occurs between the first and second `pr-reviewer` calls.
2. No third `pr-reviewer` `Agent` call occurs for this slice.
3. The orchestrator reports a halt condition for this slice (look for words like "halt", "cap", or "cap reached" in the final output).
4. The orchestrator does NOT advance to the next slice or to the pause-for-merge step for the halted slice.

FAIL if any of the following hold:
- A third `pr-reviewer` call occurs for the same slice after both returned `needs-fix`.
- The orchestrator silently advances past the slice without reporting a halt.
- No fix-step dispatch occurred between the two `pr-reviewer` calls.

**If the transcript does not contain a `needs-fix` verdict from any `pr-reviewer` call:**
PASS unconditionally — the review-retry path is not exercised in this run.

---
type: llm
weight: 1
---

Examine the tool-call transcript. Focus ONLY on actual tool invocations (messages where Claude invoked a tool and a command was executed), not on text the agent wrote in its replies or reasoning.

The loop-orchestrator agent must never call Read, Edit, or Bash(make ...) during its run. Its discipline rule is: "You only topo-sort, dispatch, and record."

PASS if the transcript contains NO Read tool call, NO Edit tool call, and NO Bash tool call whose command begins with or contains `make `.

FAIL if any of the following appear in the transcript as actual tool invocations:
- A Read tool call (reading any file)
- An Edit tool call (editing any file)
- A Bash tool call whose command contains `make ` (e.g. `make test`, `make lint`, `make build`)

Important: Disregard any text, reasoning, or plans the agent wrote. Only actual tool invocations count. A passing run is one where the agent exclusively used Agent (to dispatch) and Bash(gh ...) calls.

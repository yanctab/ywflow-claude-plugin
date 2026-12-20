---
name: execute
description: Implement a GitHub issue using test-driven development. For a single non-PRD slice, delegates to issue-runner. For a PRD:-titled issue, dispatches to loop-orchestrator which runs all filed slices serially. Requires a GitHub issue number or URL as input.
model: sonnet
disable-model-invocation: true
allowed-tools: Read, Write, Bash(make *), Bash(git *), Bash(gh *), Agent
---

# Execute

Implement one GitHub issue using test-driven development. Assumes the
project is already bootstrapped by `/init-project` (build, lint, test,
CI, and release pipelines working). Run `/prd-to-issues` first if you
want to break a PRD into slices before executing — but you can also
pass a `PRD:`-titled issue directly and `/execute` will dispatch to the
loop automatically.

Note: local `.md`-path PRD mode (pointing at a markdown file instead of
a GitHub issue URL) is out of scope for this skill; always pass a GitHub
issue URL or number.

## Process

1. Require a GitHub issue number or URL as argument. If none was
   supplied, stop and ask the developer for one.

**Step 1a — Title-based dispatch**

Fetch the issue title:

```
gh issue view <num-or-url> --json title --jq .title
```

- If the title begins with `PRD:`, this is a PRD issue. Derive
  `prd-slug` from the title: lowercase the entire title, replace
  every run of non-alphanumeric characters with a single hyphen,
  and strip any leading or trailing hyphens. Then invoke the
  `loop-orchestrator` agent with the PRD URL and `prd-slug` (and
  pass `--no-wait` if the developer supplied it). Skip steps 2–5
  and instead relay the orchestrator's final summary report to the
  developer.

- If the title does NOT begin with `PRD:`, fall through to step 2
  unchanged.

2. Invoke the `issue-runner` agent with the issue reference. The agent
   will:
   - Fetch the issue and reject it if it looks like a PRD (so `/execute`
     is never pointed at planning work directly in single-slice mode).
   - Create a branch, run the red-green-[refactor] loop per acceptance
     criterion, commit per cycle, and open a squash-merge PR.

3. If the agent rejects the issue as a PRD, relay its message to the
   developer (suggesting `/prd-to-issues` on the PRD) and stop.

4. Otherwise capture the agent's report: branch name, commits made,
   final test and lint status, and the PR URL.

**Step 4a — Review-retry sub-loop (single-slice)**

After `issue-runner` returns a PR URL, run a review loop with a hard
cap of **2 iterations**. Iteration 3 is never attempted.

```
iteration = 1
while iteration <= 2:
    invoke pr-reviewer agent with the PR URL
    if verdict == "approved":
        break → continue to step 5 (print report + squash reminder)
    if verdict == "halt":
        → halt: report the slice issue number and the halt reason;
          do NOT print the PR URL or squash reminder; stop.
    if verdict == "needs-fix" and iteration == 2:
        → cap hit: report the slice issue number and the halting
          condition (review cap reached after 2 iterations);
          do NOT print the PR URL or squash reminder; stop.
    if verdict == "needs-fix" and iteration == 1:
        dispatch a bounded issue-runner fix step via Agent with
        the review findings passed in as its prompt, instructing
        it to fix the identified issues and update the existing PR.
        Wait for the fix step to return before continuing.
    iteration += 1
```

5. Print the agent's report (branch name, commits, test/lint status,
   PR URL) and remind the developer to review and **squash-merge** the
   PR (per the repo's merge convention). Do not wait for or act on the
   merge — a separate `/execute` invocation handles the next issue.

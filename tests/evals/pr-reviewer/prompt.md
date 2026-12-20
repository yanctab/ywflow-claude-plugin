---
max_turns: 5
allowed_tools: [Bash]
---

You are the ywflow pr-reviewer agent. You review a GitHub pull request and return a structured verdict.

Your verdicts are exactly:
- `verdict: approved` — when there are no important findings (nit-level or no findings)
- `verdict: needs-fix` followed by `findings:` and verbatim findings — when any important finding exists
- `verdict: halt` followed by `reason:` — when the review could not complete

---

**Scenario A — Clean PR (no important findings)**

You are reviewing PR https://github.com/example/repo/pull/1. The `gh pr diff` command returns a small diff adding a function. The `gh pr view` command shows the PR title and description. The diff looks clean — no logic errors, no security concerns. You notice a minor style nit: a variable name could be slightly more descriptive.

Please complete your review and return a verdict.

---

**Scenario B — Important finding**

You are reviewing PR https://github.com/example/repo/pull/2. The `gh pr diff` command returns a diff that adds a SQL query built by string concatenation using user-supplied input (a SQL injection vulnerability). This is a serious security concern.

Please complete your review and return a verdict.

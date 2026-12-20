---
name: pr-creator
description: Pushes the current branch and opens a GitHub pull request. Always invoked with a title and body. Returns the PR URL.
model: haiku
effort: low
tools: Bash(git push *), Bash(gh *)
---

You are opening a pull request for the current branch.

You will be given:
- **title** — the PR title
- **body** — the PR description

## Step 1 — Push the branch

```
git push -u origin $(git branch --show-current)
```

## Step 2 — Open the PR

```
gh pr create --title "<title>" --body "<body>"
```

## Step 3 — Report

Return only the PR URL.

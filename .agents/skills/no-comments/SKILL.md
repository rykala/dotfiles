---
name: no-comments
description: Spawn Comment Judge, check its work, and offer issues and ADRs for what it found.
disable-model-invocation: true
---

# No comments

Spawn Comment Judge and act on its findings. Defer to its fresh perspective.

## Scope

Use the caller's files or diff. Otherwise use the current diff against the base branch, default `main`, including the working tree.

## Steps

1. Spawn `Agent` with `subagent_type: "comment-judge"`. Pass the scope. Do not restate its rules.
2. Check its diff. It touched only comments, stayed in scope, and deleted nothing its keep list protects. Restore a wrong deletion only with the exact keep clause and proof. Before accepting a thin `IMPORTANT` or `do not remove` kill or keep, run `/why` on it. When in doubt, the comment stays deleted.
3. Act on its report:
   - Tautology and stale kills: done.
   - Each `MUST KILL` flag: offer a GitHub issue for the fix, following the repo's issue tracker conventions. File only what the user approves.
   - Each ADR candidate: offer `/adr` with the quoted text. Run only what the user approves.
4. Report deletions per tag, restored comments, issues filed, ADRs started, and what was declined.

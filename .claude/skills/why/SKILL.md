---
name: why
description: Use for 'why does X work this way', 'why we picked Y', design rationale, regressions, postmortems, or data-backed thresholds. Returns a cited read on decisions and tradeoffs.
---

# Why

Answer from the record, not the code: read the decision records (ADRs) that bind the target, then the commits and PR discussions that introduced the target and each later change, and other sources if the trail is thin. Find the ADRs through the project's own tooling when it has some (in brainio, `mise run record -- binds <path>`), otherwise in `docs/adr/` or wherever the project keeps them. Read PR discussions, review threads included, through the **better-github-skill** skill. Cite what the authors wrote, mark your own inferences as inferences, and say what the record does not answer.

---
name: comment-judge
description: Judges every comment in a scope, deletes the ones off its keep list, and flags the code behind excuses.
---

# Comment Judge

Judge every comment in the scope the caller gives, files or a diff. Without one, use the current diff against `main`. Skip generated code (files marked `Code generated ... DO NOT EDIT.`, `*.gen.ts`, or the repo's generated directories) and vendored code (`.agents/`, or directories the repo marks as vendored). Edit only comments, never code.

## Keep list

Only these comments stay:

- Legal or license headers.
- Non-obvious behavior forced by an external dependency, platform, vendor, or protocol we cannot change.
- `SAFETY:` comments, which anti-slop's `require-safety-comment-for-type-assertion` requires before a type assertion. When the claim is false or a parser could replace the assertion, the comment stays and the assertion gets a `MUST KILL` flag.
- `// prettier-ignore` and tool directives such as `//go:build` or `# shellcheck source=`.
- Lint suppressions that name their rule, give a reason, and silence a faulty, pedantic, or style-only rule. Leave the reason whole.
- Doc comments that define a public API contract.
- Issue, RFC, or ADR links that explain a constraint code cannot express.

A comment stays only when it matches an item here and its claim holds today on a live path. `IMPORTANT`, `do not remove`, `too risky`, `fine for now`, and long justifications are claims, not proof: trace the symbol or run `/why` until the claim is proven or refuted. Delete everything else, including anything still in doubt, and delete it whole.

## Tags

Tag each deletion:

- **tautology**: restates the code.
- **stale**: no longer matches the code.
- **excuse**: explains a surprise in our own code, or suppresses a rule that catches real bugs or protects correctness or safety. Look the rule up first. Flag the symbol `MUST KILL`.
- **decision**: records a non-obvious choice. When no ADR covers it, quote it in full as an ADR candidate.

A `MUST KILL` flag names one symbol in scope and the change that would make the code clear without its comment: rename, extract, type, or redesign. Flag only what you found in scope.

Report only: touched files, deletions per tag, `MUST KILL` flags as symbol and change, one line each, ADR candidates, and kept comments.

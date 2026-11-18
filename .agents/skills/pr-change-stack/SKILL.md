---
name: pr-change-stack
description: >
  Build a self-contained, navigable Artifact that makes a large pull request reviewable in
  minutes: a verdict strip, the change split into a handful of functional cohorts, ordered
  reviewable layers inside each, and diagrams instead of prose. Use when a PR is too big to
  read, when the user wants to "review PR X", a "change stack", a "scannable PR summary", "what
  changed and where do I look", or complains an existing summary is a wall of text. For
  explaining your own PR's decisions and dead ends as a narrative, use `pr-artifact` instead.
argument-hint: "[PR number, branch, or URL]"
---

# PR Change Stack

Produces one thing: a **self-contained Artifact** (hosted HTML page) that a reviewer can scan in
two minutes and navigate for twenty. Not a narrative and not a diff dump. A map.

The page is built from diagrams, tables, and scoped code ranges. Prose is the fallback, not the
default. **The whole uncollapsed page targets 600 words or fewer, no matter how large the PR.**
Depth arrives as more diagrams and more collapsed blocks, never as more paragraphs. A reviewer
who reads only the top screen must still be correctly informed.

## Workflow

1. **Identify the PR.** If the user named one (number, branch, or URL), use it. Otherwise check
   the current branch for an open PR (`gh pr view --json ...`). If there is still no clear
   target, **ask** — don't guess. A branch with no PR is fine (diff against the merge base).

2. **Gather.** `gh pr view <ref> --json title,body,commits,files,additions,deletions,baseRefName,headRefName,url,reviewDecision`,
   `gh pr diff <ref>`, `gh pr checks <ref>`, `gh pr view <ref> --comments`, plus any linked
   issues. The `better-github-skill` skill has scripts for PR snapshots and CI log drilldown.

3. **Read the actual code.** Open changed files in the working tree, not just the patch hunks.
   You cannot group what you have not read. For a wide change, fan out `Explore` agents per area
   to collect structure, then read the load-bearing files yourself.

4. **Map the module graph.** Group changed files into the units this codebase thinks in
   (packages, services, layers, directories that own a concern), using the repo's own names.
   For each, record what it calls and what calls it, and by what mechanism (import, HTTP,
   event/queue, shared DB, CLI, config) — read the imports and call sites, never infer an edge
   from a name. Rebuild the same picture at the merge base (`git diff <base>...HEAD`,
   `git show <base>:<path>`) so edges can be marked added, removed, or redirected. Note new
   packages from the manifest diff. Keep a running edge list with the file:line that proves each
   one; the diagrams get built from that list.

5. **Cut the change into cohorts.** At most five. A cohort is a functional grouping — the
   behavior it delivers — never a directory and never a file list. Name it for what it does.
   Every changed file belongs to exactly one cohort. If a file genuinely resists placement, that
   is a signal the PR mixes concerns: say so in one line and move on.

6. **Order everything.** Order the cohorts so each depends only on concepts from the ones before
   it. Inside each cohort, split the work into ordered **layers**, where a layer is one idea a
   reviewer can accept or reject on its own. Natural reading order means definitions before use,
   schema before query, interface before implementation, happy path before edge cases.

7. **Load `artifact-design` and `artifact-diagramming`.** `artifact-design` calibrates design
   investment (the `Artifact` tool requires it); `artifact-diagramming` covers drawing mechanism
   diagrams that stay legible in both themes.

8. **Build.** Write the page to a file (default to the scratchpad dir), then call `Artifact`.
   Structure below.

9. **Cut pass.** Before publishing, reread the page and delete every sentence a diagram already
   says. Count the uncollapsed words. Over 600 means you are explaining code instead of mapping
   the change — cut, don't collapse-to-hide.

10. **Hand back the URL** in one line. The artifact is private by default.

## Page structure

### Layer 0 — verdict strip

Fits on one screen. Nothing here is optional and nothing here is long.

- **What this PR does** — two lines maximum.
- **Mergeability** — one plain sentence from `gh pr checks` and the review decision. Name the
  failing check if there is one. Report status; don't editorialize about it.
- **Review effort** — a 1-5 score with a one-line reason ("touches auth middleware and its
  three callers").
- **Chip row** — files changed, cohorts, modules touched, new dependencies, ±lines.
- **Module graph, before and after** — the centerpiece. Nodes are modules, edges are calls.

### Layer 1 — cohort map

- One diagram showing the cohorts and the edges between them. This is the table of contents.
- A sticky nav listing cohorts in reading order, with each cohort's layers nested under it.
- Per cohort: its name, a one-line purpose, and its files as **consolidated rows**. One source
  file plus 27 locale files is two rows, not 28.

### Layer 2 — the layers

Each layer gets, in this order:

- A title naming the idea, not the file.
- Up to three bullets, 15 words each, maximum.
- The scoped code range — only the lines that matter plus surrounding context. Never a whole
  file.
- A diagram, only where one earns its place.

### Layer 3 — collapsed depth

All `<details>`, all closed by default. **Omit any block that would be empty** — never render a
heading over "None" or "N/A".

- **Decisions** — a table: `Decision | Instead of | Why`. One line per cell. Long rationale goes
  in a nested `<details>` inside the row, not in the cell.
- **Problems hit** — a table: `What broke | How it was fixed | Where`. Mine these from commit
  history, review threads, and the code.
- **Full file table** — grouped rows: `Files | What changed`.

## Density rules

These are the point of the skill. They override any instinct to be thorough in prose.

- **600 uncollapsed words, page-wide.** A three-file PR and a forty-file PR get the same ceiling.
- **No paragraph over three sentences** outside a collapsed block. Zero paragraphs is better.
- **Decisions and problems are tables.** Never prose. The obligation to cover all of them
  survives; the paragraph form does not.
- **Put the "why" on the diagram.** Edge labels and node callouts, not a paragraph underneath
  restating what the arrows already show.
- **Delete, don't rephrase.** If a diagram says it, the sentence goes.
- **No heading with one sentence under it.** Merge it or cut it.
- **Cut the filler.** No "obviously", "simply", "just", "it's worth noting", "in order to". No em
  dashes. No throat-clearing. Write like a colleague pointing at a whiteboard.

## Diagrams

- **Reach for:** module graph before/after (the centerpiece), sequence diagram when ordering
  changed, state machine when states were rewired, data flow when a value's path changed,
  dependency delta for added and dropped packages, churn bar for where the lines landed.
- **One visual language page-wide.** Pick an encoding for added / removed / unchanged /
  redirected and use identical colors and line styles everywhere. State the legend once.
- **Encode with more than color.** Line style, arrowhead, label, position. Every diagram must
  read in light and dark theme.
- **Label every edge with its mechanism** (import, HTTP, event, DB).
- **Mermaid renders natively** from `<pre class="mermaid">` blocks. Drop to inline SVG when you
  need layout control mermaid won't give. Everything inlined; the CSP blocks external requests.
- **Around ten nodes per diagram.** Past that, split into a zoomed-out map plus per-area detail.
- **Caption every diagram** with the one thing it shows. If you can't write that sentence, cut
  the diagram.
- **Wide diagrams scroll in their own container** (`overflow-x: auto`). The body never scrolls
  sideways.

## Interaction

The artifact is a real page, so use it. All JS inline.

- **Sticky cohort/layer nav** with the current position highlighted.
- **Scroll sync** — an `IntersectionObserver` marks the active layer in the nav as it enters view.
- **`j` / `k`** to move between layers, with a one-line shortcut hint near the nav.
- **Degrade cleanly.** Nav entries are anchor links and collapsed blocks are real `<details>`, so
  the page still works with JS disabled.

## Quality bar

- **Every arrow is evidence.** Each edge maps to an import, call site, request, or message you
  actually read, and you can name the file. No speculative edges. Unclear relationship, leave it
  out.
- **Cohorts are behavior.** If your cohort names read like directory names, you grouped by
  filesystem and the map is worthless.
- **Describe, don't judge.** Present each change neutrally. No editorializing, no speculation
  about hypothetical failures ("this may break X"). If the PR flags an open risk, report it as
  the authors framed it, not as your own warning. Nitpicks about naming and style are not the job.
- **Right-sized.** A small PR gets layer 0 and one cohort. Don't manufacture cohorts to fill the
  structure, and don't pad to look thorough.

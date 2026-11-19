---
name: pr-artifact
description: >
  Build a self-contained visual Artifact that narrates the story behind a pull request — the
  problem it solves, every decision and the alternatives it beat, every problem hit along the
  way, and diagrams of how the changed modules now talk to each other. Use when the user wants
  to "explain my PR", "write up why I built it this way", "document the decisions in this
  branch", or a "PR walkthrough" that carries rationale. To make a large PR navigable and
  scannable rather than narrated, use `pr-change-stack` instead. Asks which PR if not given.
argument-hint: "[PR number, branch, or URL]"
---

# PR Review Artifact

Produces one thing: a **self-contained Artifact** (hosted HTML page) that guides a reviewer
through a pull request. Not a diff dump — a narrative. It explains _what_ changed, _why_ each
decision was made, and _what problems came up and how they were solved_, ordered so the reader
builds understanding as they scroll.

Diagrams carry the page. The module graph before and after, the flows that changed, the shape of
the thing. Prose annotates the pictures rather than substituting for them.

The goal is that someone who has never seen the branch can read the artifact top-to-bottom and
land in the diff already knowing what to look at and why.

## Workflow

1. **Identify the PR.** If the user named one (number, branch, or URL), use it. Otherwise check
   the current branch for an open PR (`gh pr view --json ...`). If there's still no clear
   target, **ask which PR** — don't guess. Accept a branch with no PR too (diff against the
   merge base).

2. **Gather everything.** Pull the full picture, not just the diff:
   - `gh pr view <ref> --json title,body,commits,files,additions,deletions,baseRefName,headRefName,url`
   - `gh pr diff <ref>` for the full patch; `gh pr view <ref> --comments` for review discussion.
   - Linked issues (from the body / commit trailers) — read them for the _original_ problem.
   - The commit history is the story of how the change evolved. Read messages in order; false
     starts, reverts, and fix-up commits are where "problems encountered" hide.

3. **Read the actual code.** Open the changed files in the working tree, not just the patch
   hunks — you need the surrounding context to explain a decision honestly. For a large PR,
   fan out `Explore` agents to map the change surface, then read the load-bearing files
   yourself. Do not narrate code you have not read.

4. **Reconstruct the story.** Before writing anything, be able to answer:
   - **The problem** — what wasn't working / was missing before this PR.
   - **The shape** — the handful of moving parts and how they fit together now.
   - **Every decision** — what was chosen, what the alternatives were, why this one won. Ground
     each in real evidence (a commit, a comment, the code). Never invent a rationale.
   - **Every problem encountered** — bugs, dead ends, tricky edge cases, things that fought
     back — and how each was resolved. This is the most valuable and most-skipped section.
   - **Technical impact** — where the change couples to the rest of the system, what its blast
     radius is, what other subsystems now depend on it or are affected. Describe it; don't
     grade it. This is a high-level read, not a hunt for nits.

5. **Map the module graph.** Work the change at the module level, not the file level:
   - **Which modules changed** — group the changed files into the units this codebase actually
     thinks in (packages, services, layers, directories that own a concern). Use the repo's own
     names for them.
   - **Who talks to whom** — for each changed module, what it calls and what calls it, and by
     what mechanism (direct import, HTTP, event/queue, shared DB, CLI, config). Read the imports
     and the call sites. Never infer an edge from a name.
   - **What it looked like before** — build the same picture at the merge base
     (`git diff <base>...HEAD`, `git show <base>:<path>`) so the diagram can show which edges
     appeared, vanished, or flipped direction.
   - **New dependencies** — added packages from the manifest/lockfile diff, new cross-module
     imports, new external services. Flag any edge that crosses a boundary the repo otherwise
     keeps clean.

   For a wide change, fan out `Explore` agents per module to collect edges, then assemble the
   graph yourself. Keep a running list of every edge and the file:line that proves it — the
   diagrams are built from that list.

6. **Load `artifact-design` and `artifact-diagramming`.** Invoke `artifact-design` to calibrate
   how much design investment this warrants (the `Artifact` tool requires this), and
   `artifact-diagramming` for how to draw mechanism diagrams that stay legible in both themes.

7. **Build the Artifact.** Write the page to a file (default to the scratchpad dir), then call
   `Artifact`. See the content contract and diagram sections below.

8. **Hand back the URL** in one line. The artifact is private by default; the user shares it if
   they want.

## Content contract

The artifact must, at minimum:

- **Guide the reader.** Structure it as a walkthrough with a clear reading order, not a flat
  list of files. Open with a TL;DR / the problem being solved, then tour the change in an order
  that builds understanding, then close with its technical impact (coupling, blast radius).
- **Show the module graph.** Early, right after the TL;DR, so the reader has the map before the
  tour. Diagram the changed modules and the calls between them. When edges changed, show before
  and after. Label every edge with its mechanism (import, HTTP, event, DB). Mark added, removed,
  and redirected edges distinctly. Include unchanged neighbors only where they are what the
  change connects to. Follow the diagram with a short prose read: what got coupled, what got
  decoupled, which modules now sit on the critical path.
- **Explain every decision.** For each meaningful choice: what was decided, the alternatives,
  and why. Keep it honest — if a decision was a pragmatic compromise, say so.
- **Explain every problem encountered.** What went wrong or was hard, and how it was resolved.
  Pull these from commit history, review threads, and the code itself.
- **Plain English, human voice.** Write like a colleague explaining their PR over coffee. Short
  sentences. No em dashes. No filler ("obviously", "simply", "just"). No LLM throat-clearing.

## Diagrams

Lean on them. Any passage describing a mechanism, a flow, or a set of relationships earns a
diagram, and the prose around it points at parts of the picture.

- **The set worth reaching for:**
  - **Module graph, before and after** — the centerpiece. Nodes are modules, edges are calls.
  - **Sequence diagram** — for a request, job, or lifecycle whose ordering changed. Put the old
    ordering beside the new one when what moved is the point.
  - **State machine** — when the change adds, removes, or rewires states or statuses.
  - **Data flow** — where a value is produced, transformed, stored, and read, when that path
    changed.
  - **Dependency delta** — packages and services added or dropped, and which module pulled each
    one in.
  - **Churn bar** — where the lines landed, per module. One chart, not a dashboard.
- **One visual language across the whole page.** Pick an encoding for added / removed /
  unchanged / redirected and use identical colors and line styles in every diagram. State the
  legend once. The reader should never have to relearn the key.
- **Encode with more than color.** Line style, arrowhead, label, position. Never color alone.
  Every diagram has to read in both light and dark theme (see `artifact-diagramming`).
- **Mermaid for graphs and sequences** — artifacts render it natively from `<pre class="mermaid">`
  blocks, no library needed. Drop to inline SVG when you need layout control mermaid won't give
  you. Everything inlined; the CSP blocks all external requests.
- **Cap each diagram around ten nodes.** Past that, split it: one zoomed-out map of the whole
  change, then a detail diagram per area. A diagram nobody can trace is worse than a paragraph.
- **Caption every diagram** with the single thing it shows. If you cannot write that sentence,
  the diagram is decoration. Cut it.
- **Wide diagrams scroll inside their own container** (`overflow-x: auto`). The page body never
  scrolls sideways.

## Quality bar

- **Stay at altitude.** This is about consequences and coupling, not nitpicks. Explain what a
  decision touches and how pieces depend on each other. Do not critique naming, style, or
  micro-optimize an algorithm — that is not the job.
- **Describe, don't judge.** Present each decision and problem neutrally: what the situation was
  and how it was approached. Do not editorialize or speculate about hypothetical failures ("this
  may cause X", "this could break Y"). Let the reader draw the conclusion. If the PR itself
  flags an open risk, report it as the authors framed it, not as your own warning.
- **Every arrow is evidence.** Each edge must map to an import, call site, request, or message
  you actually read, and you should be able to name the file it lives in. No aspirational or
  speculative edges. If a relationship is unclear, leave it out instead of guessing.
- **Right-sized.** Match effort to the PR. A three-line fix gets a short page; a subsystem
  rewrite earns diagrams and sections. Don't pad a small PR into a big artifact. If the change
  sits inside one module and moves no edges, say that in a sentence and skip the graph — a
  one-node diagram is noise.

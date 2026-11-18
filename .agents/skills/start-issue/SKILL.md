---
name: start-issue
description: Start work on a GitHub issue in a fresh git worktree opened as a Herdr workspace (TUI) or space (desktop app) with a Claude Code tab and a Neovim tab. Use when the user says "start work on #123", "start issue 123", "pick up GH issue #123 from develop", or similar. Requires gh and either the Herdr TUI (HERDR_ENV=1) or the Herdr desktop app (HC_TERMINAL_ID set).
---

# Start Issue

Turn a GitHub issue into a new branch + worktree + Herdr workspace with two tabs: `claude` and `vim`.

## Inputs

- Issue number (required), e.g. `#123` or `123`.
- Base branch (optional). Default `main`. "from develop" means base `develop`.
- Repository: the git repo of the current working directory.

## 1. Preconditions

```bash
git rev-parse --show-toplevel
echo "HERDR_ENV=${HERDR_ENV:-} HC_TERMINAL_ID=${HC_TERMINAL_ID:-}"
```

Pick the mode:

- `HERDR_ENV=1` → **TUI** mode (`herdr` CLI).
- otherwise `HC_TERMINAL_ID` non-empty → **App** mode (`herdr-app` desktop window).
- neither, or not a git repo → say so and stop.

## 2. Read the issue

```bash
gh issue view <n> --json number,title,labels
```

## 3. Derive the branch name

Format: `<type>/<n>-<slug>`, e.g. `fix/123-login-redirect-loop`.

Pick `<type>` (Conventional Commits types) in this order:

1. Labels: `bug` → `fix`; `enhancement`/`feature` → `feat`; `refactor` → `refactor`; `documentation`/`docs` → `docs`; `chore`/`dependencies` → `chore`; `performance` → `perf`; `test` → `test`; `ci` → `ci`.
2. A Conventional Commits prefix in the title (`fix: ...`, `feat(api): ...`) → that type; strip the prefix before slugging.
3. Otherwise infer from the title's intent; default `feat`.

`<slug>`: title lowercased, non-alphanumerics collapsed to `-`, trimmed of leading/trailing `-`, at most ~40 chars cut on a word boundary.

If the branch already exists locally or on `origin`, or `gh issue develop --list <n>` shows a linked branch, stop and tell the user instead of reusing or renaming it.

## 4. Create the linked branch on GitHub

```bash
gh issue develop <n> --name <branch> --base <base>
git fetch origin <branch>
```

This creates `<branch>` on `origin` from `<base>` and links it to the issue (Development sidebar), so the PR closes the issue.

Never focus the new workspace/space, tabs, or panes in either mode; the user stays where they are.

## 5–7 TUI mode

### 5. Create worktree + workspace

```bash
herdr worktree create --cwd "$PWD" --branch <branch> --base origin/<branch> --label "#<n> <short title>" --no-focus
git -C <worktree_path> branch --set-upstream-to=origin/<branch>
```

The worktree directory comes from Herdr config (`[worktrees] directory`); do not pass `--path`. From the JSON response read:

- `.result.workspace.workspace_id`
- `.result.tab.tab_id`
- `.result.root_pane.pane_id`
- `.result.worktree.path`

### 6. Claude tab

```bash
herdr tab rename <tab_id> claude
herdr agent start issue-<n> --kind claude --pane <root_pane_id>
```

Do not send it a prompt.

### 7. Vim tab

```bash
herdr tab create --workspace <workspace_id> --cwd <worktree_path> --label vim --no-focus
herdr pane run <new_root_pane_id> nvim
```

Read the new pane ID from `.result.root_pane.pane_id`.

## 5–7 App mode

The desktop app cannot create worktrees and does not run TUI plugins, so create the worktree with git and copy included files yourself.

`herdr-app do` talks to the window over `~/.config/herdr-app/herdr-app.sock`, which the Bash sandbox blocks ("Operation not permitted"); run those calls with the sandbox disabled.

### 5. Create worktree

Path: `<dir>/<repo>/<branch with / replaced by ->`, where `<dir>` is `worktrees.directory` from `~/.config/herdr-app/settings.json` (default `~/.herdr/worktrees`, `~` expanded) and `<repo>` is the basename of the main working tree.

```bash
git worktree add <worktree_path> <branch>
git -C <worktree_path> branch --set-upstream-to=origin/<branch>
HERDR_PLUGIN_EVENT_JSON='{"worktree":{"path":"<worktree_path>"}}' ~/.config/herdr/worktree-include/copy-included.sh
```

### 6. Space with Claude tab

```bash
herdr-app do space.new --name "#<n> <short title>" --folder <worktree_path> --tab claude --argv '["claude"]' --focus false
```

Do not pass `--task`. Read the space ID from the reply; if it has none, find the space by name in `herdr-app ls` (`.spaces[].id`).

### 7. Vim tab

```bash
herdr-app do tab.new --space <space_id> --name vim --folder <worktree_path> --argv '["nvim"]' --focus false
```

## 8. Report

One short summary: mode, issue title, branch, base, worktree path, workspace/space ID.

If any step after `gh issue develop` fails, report what was created so far (remote branch, worktree, workspace/space); do not delete any of it.

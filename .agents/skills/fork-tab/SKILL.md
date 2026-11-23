---
name: fork-tab
description: Fork the current Claude Code session into a new Herdr tab (TUI) or desktop-app tab and continue it there. Use when the user runs /fork-tab. Requires the Herdr TUI (HERDR_ENV=1) or the Herdr desktop app (HC_TERMINAL_ID set).
disable-model-invocation: true
---

# Fork Tab

Open a new tab in the current Herdr workspace/space running:

```bash
claude --resume "$CLAUDE_CODE_SESSION_ID" --fork-session
```

The fork gets a new session ID and the conversation history up to this point.

## 1. Pick the mode and folder

```bash
echo "HERDR_ENV=${HERDR_ENV:-} HC_TERMINAL_ID=${HC_TERMINAL_ID:-} SESSION=${CLAUDE_CODE_SESSION_ID:-}"
git rev-parse --show-toplevel 2>/dev/null || pwd
```

Use the printed path as `<folder>`. Claude Code stores sessions per project folder, and the shell's `$PWD` may have drifted, so `--resume` from `$PWD` can miss the session.

- `CLAUDE_CODE_SESSION_ID` empty → say so and stop.
- `HERDR_ENV=1` → **TUI** mode.
- otherwise `HC_TERMINAL_ID` non-empty → **App** mode.
- neither → say you are not running inside Herdr and stop.

## 2a. TUI mode

```bash
herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd <folder> --label fork --focus
```

Read `.result.root_pane.pane_id`, then:

```bash
herdr pane run <root_pane_id> "claude --resume $CLAUDE_CODE_SESSION_ID --fork-session"
```

## 2b. App mode

`herdr-app` talks to the window over `~/.config/herdr-app/herdr-app.sock`, which the Bash sandbox blocks; run these calls with the sandbox disabled.

Find the space containing this terminal:

```bash
herdr-app ls | jq -r --arg t "$HC_TERMINAL_ID" '.spaces[] | select(any(.tabs[].terminals[]; .terminal==$t)) | .id'
```

If empty, say so and stop. Otherwise:

```bash
herdr-app do tab.new --space <space_id> --name fork --folder <folder> \
  --argv "[\"claude\",\"--resume\",\"$CLAUDE_CODE_SESSION_ID\",\"--fork-session\"]" --focus true
```

## 3. Report

One line: mode and the new tab ID.

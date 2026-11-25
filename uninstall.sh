#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$DOTFILES"

"$DOTFILES/desk-watcher/desk-watcher.sh" uninstall

unlink_lazygit() {
  if ! command -v lazygit >/dev/null 2>&1; then
    echo "lazygit: not installed, skipping"
    return
  fi

  local src dest
  src="$DOTFILES/.config/lazygit/config.yml"
  dest="$(lazygit -cd)/config.yml"

  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    rm "$dest"
    echo "lazygit: unlinked $dest"
  fi

  if [ -e "$dest.bak" ] && [ ! -e "$dest" ]; then
    mv "$dest.bak" "$dest"
    echo "lazygit: restored $dest from backup"
  fi
}

unlink_lazygit

stow --dir="$DOTFILES" --target="$HOME" --delete .
echo "stow: unlinked $DOTFILES from $HOME"

echo "terraform: kept plugin cache at $HOME/.terraform.d/plugin-cache (stacks may link into it)"

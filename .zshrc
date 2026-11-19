# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

# Allows to use ctrl+c/z/d
bindkey -e

# Thrash
alias rm=trash

# Custom aliases
alias ghw="gh repo view -w"
alias zshconfig="vim ~/.zshrc"

# sfw (safe package manager wrapper)
# alias npm="sfw npm"
# alias npx="sfw npx"
# alias pnpm="sfw pnpm"
# alias pn="sfw pnpm"
# alias pnpx="sfw pnpx"
# alias yarn="sfw yarn"
# alias bun="sfw bun"

alias cl="CLAUDE_CODE_NO_FLICKER=1 claude"

## k8s
autoload -U compinit && compinit
source <(kubectl completion zsh)
alias kctx="kubectx"
alias kns="kubens"

# VIM
alias vim=nvim

# Kubectl
alias k=kubectl
compdef k=kubectl

# Docker
source /Users/rykala/.docker/init-zsh.sh || true # Added by Docker Desktop

# Volta (prepend so it wins over /opt/homebrew/bin added by brew shellenv)
path=("$HOME/.volta/bin" $path)

# PSQL
path+=("/opt/homebrew/opt/libpq/bin")

# Eza 
alias ls='eza -F -gh --group-directories-first --git-ignore --icons=always --color-scale all --hyperlink'
alias lh='ls -d .*'
alias lD='ls -D'
alias lc='ls -1'

alias ll='ls -l'
alias la='ll -a'

if [[ "$EZA_ENABLE_SORT_ALIASES" = 1 ]]; then
  alias lA='ll --sort=acc'
  alias lC='ll --sort=cr'
  alias lM='ll --sort=mod'
  alias lS='ll --sort=size'
  alias lX='ll --sort=ext'
  alias llm='lM'
fi

if [[ "$EZA_ENABLE_EXTENDED_ALIASES" = 1 ]]; then
  alias l='la -a'
  alias lsa='l'
  alias lx='l -HimUuS'
  alias lxa='lx -Z@'
fi

alias lt='ls -T'
alias tree=lt

# Starship
export STARSHIP_CONFIG="$HOME/.starship.toml"
eval "$(starship init zsh)"

# Zsh plugins
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# pnpm
# Volta owns the pnpm binary, so PNPM_HOME is deliberately not on PATH (it is
# only the store/global root). Upgrade with `volta install pnpm@<v>` — never
# `pnpm self-update` / `pnpm setup`, which write shims Volta's shim shadows.
export PNPM_HOME="/Users/rykala/Library/pnpm"
# pnpm end

export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH="$HOME/.cargo/bin:$PATH"

# Zoxide (must be last)
eval "$(zoxide init --cmd cd zsh)"

# Cloudflare tunnels: brain -> brain.boomeranq.com, boomeranq -> local.boomeranq.com
alias tunnel-brain='cloudflared tunnel --config ~/.cloudflared/brain.yml run brain-dev'
alias tunnel-boomeranq='cloudflared tunnel --config ~/.cloudflared/config.yml run stamp-dev-assets'
eval "$(~/.local/bin/mise activate zsh)"
eval "$(~/.local/bin/mise completion zsh)"

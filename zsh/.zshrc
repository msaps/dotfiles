# ZSH Config
export ZSH=~/.oh-my-zsh # Path to your oh-my-zsh installation.
ZSH_THEME="agnoster" # Theme
ZSH_DISABLE_COMPFIX=true

# Plugins
source ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
plugins=(git z xcode macos zsh-autosuggestions)

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"
export PATH="$HOME/.local/bin:$PATH"
export HOMEBREW_NO_ENV_HINTS=1

# PNPM
export PATH="$HOME/Library/pnpm/bin:$PATH"

# Rbenv
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init - zsh)"

# User configuration
export LANG=en_US.UTF-8

# FZF
eval "$(fzf --zsh)"

# Aliases
alias zshconfig="code ~/.zshrc"
alias update-dotfiles='git -C "$HOME/.dotfiles" pull --ff-only --no-rebase --no-autostash'
alias lg="lazygit"
alias code="code ./"
alias l="ls"
alias tower="gittower ./"
alias tw="gittower ./"
alias ddata="rm -r ~/Library/Developer/Xcode/DerivedData"
alias t="tmux"
alias tl="tmux ls"
alias tn="tmux new -s"
alias ta="tmux attach -t"
alias tk="tmux kill-session -t"

# Add Docker Desktop completions before Oh My Zsh runs compinit.
[[ -d "$HOME/.docker/completions" ]] && fpath=("$HOME/.docker/completions" $fpath)

source $ZSH/oh-my-zsh.sh

# Machine-local overrides (not tracked)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# SDKMan
export SDKMAN_DIR="${SDKMAN_DIR:-$HOME/.sdkman}"
if [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" && -r "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then
    source "$SDKMAN_DIR/bin/sdkman-init.sh" || echo "SDKMAN initialization failed." >&2
fi

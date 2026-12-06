export LANG="en_US.UTF-8"

HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=50000
SAVEHIST=50000
mkdir -p "${HISTFILE:h}"
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE INTERACTIVE_COMMENTS NO_BEEP

# macOS Option/Cmd word and line editing (Ghostty + standard terminals)
bindkey -e
autoload -U select-word-style && select-word-style bash
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[b' backward-word
bindkey '^[f' forward-word
bindkey '^U' backward-kill-line

command -v mise >/dev/null && eval "$(mise activate zsh)"
[[ -o zle && "$TERM" != dumb ]] && command -v starship >/dev/null && eval "$(starship init zsh)"
[[ -f "$XDG_CONFIG_HOME/zsh/local.zsh" ]] && source "$XDG_CONFIG_HOME/zsh/local.zsh"

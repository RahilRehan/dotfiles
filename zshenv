# Sourced by every zsh shell (interactive, login, and non-interactive `zsh -c`).
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export T3CODE_TELEMETRY_ENABLED=false

typeset -U path
path=("$XDG_DATA_HOME/mise/shims" "$HOME/.local/bin" $path)

# Agent shells send bash-style commands; unquoted globs and `==` must not abort.
unsetopt NOMATCH EQUALS

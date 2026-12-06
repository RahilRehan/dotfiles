# Re-apply PATH after macOS /etc/zprofile path_helper reorders it.
[[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/profile.local.zsh" ]] && source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/profile.local.zsh"
source "$HOME/.zshenv"

# Minimal dotfiles

Agent-first macOS setup: plain symlinks, 7 CLIs, 4 harnesses, Ghostty + Starship + Raycast + Chrome, shared `AGENTS.md`, and skills. No `chezmoi`.

## New Mac

Install [Homebrew](https://brew.sh), then:

```sh
git clone https://github.com/RahilRehan/dotfiles.git ~/personal/dotfiles
bash ~/personal/dotfiles/sync.sh --bootstrap
```

Sign in separately to `gh`, `claude`, `codex`, `cursor-agent`, and T3.

## Sync an existing Mac

```sh
git -C ~/personal/dotfiles pull --ff-only && bash ~/personal/dotfiles/sync.sh
```

Use `--no-skills` for an instant config-only sync.

## Machine-local files (untracked)

- `~/.config/zsh/local.zsh` and `~/.config/zsh/profile.local.zsh`
- `~/.gitconfig.local`, `~/.gitconfig-personal`, `~/.gitconfig-work`

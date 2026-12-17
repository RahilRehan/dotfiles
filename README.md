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

## Restore T3 Code

The [T3 backup](t3) contains environment and client preferences, keybindings, and Meltdown. The model defaults are GPT-6.3 Astra High via Codex and Gemini 4 Neon High via Antigravity.

Add an Antigravity provider with instance ID `antigravity_subscription` and sign in with **Google account** to use your Gemini plan. Give the provider any display name.

Quit T3 Code and stop its background service if it is running. From the dotfiles checkout, merge the preferences and restore the keybindings. The keybindings copy replaces the current shortcuts.

```sh
(
    set -eu
    t3_data="${T3CODE_HOME:-$HOME/.t3}/userdata"
    mkdir -p "$t3_data"
    for name in settings.json client-settings.json; do
        target="$t3_data/$name"
        input=/dev/null
        if [ -f "$target" ]; then input="$target"; fi
        tmp="$(mktemp "$target.XXXXXX")"
        if jq -s 'add' "$input" "t3/$name" > "$tmp"; then
            mv -- "$tmp" "$target"
        else
            rm -f -- "$tmp"
            exit 1
        fi
    done
    cp -- t3/keybindings.json "$t3_data/keybindings.json"
)
```

Start T3 Code and publish and select Meltdown.

```sh
t3 theme set t3/themes/meltdown.json
```

## Machine-local files (untracked)

- `~/.config/zsh/local.zsh` and `~/.config/zsh/profile.local.zsh`
- `~/.gitconfig.local`, `~/.gitconfig-personal`, `~/.gitconfig-work`

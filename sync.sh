#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BOOTSTRAP=0
SKIP_SKILLS=0

for arg in "$@"; do
    case "$arg" in
        --bootstrap) BOOTSTRAP=1 ;;
        --no-skills) SKIP_SKILLS=1 ;;
        *) echo "usage: sync.sh [--bootstrap] [--no-skills]" >&2; exit 2 ;;
    esac
done

if [[ "$BOOTSTRAP" -eq 1 ]]; then
    command -v brew >/dev/null || { echo "Install Homebrew from https://brew.sh first." >&2; exit 1; }
    HOMEBREW_CASK_OPTS="--adopt" brew bundle install --no-upgrade --file="$DIR/Brewfile"
    eval "$(brew shellenv)"
fi

mkdir -p "$HOME/.config/git" "$HOME/.config/mise" "$HOME/.config/ghostty" \
         "$HOME/.claude" "$HOME/.codex" "$HOME/.cursor/rules"

ln -sfn "$DIR/zshenv"        "$HOME/.zshenv"
ln -sfn "$DIR/zprofile"      "$HOME/.zprofile"
ln -sfn "$DIR/zshrc"         "$HOME/.zshrc"
ln -sfn "$DIR/gitconfig"     "$HOME/.gitconfig"
ln -sfn "$DIR/gitignore"     "$HOME/.config/git/ignore"
ln -sfn "$DIR/mise.toml"     "$HOME/.config/mise/config.toml"
ln -sfn "$DIR/ghostty"       "$HOME/.config/ghostty/config"
ln -sfn "$DIR/starship.toml" "$HOME/.config/starship.toml"
ln -sfn "$DIR/AGENTS.md"     "$HOME/.claude/CLAUDE.md"
ln -sfn "$DIR/AGENTS.md"     "$HOME/.codex/AGENTS.md"
ln -sfn "$DIR/AGENTS.md"     "$HOME/.cursor/rules/defaults.mdc"

(
    cd "$HOME"
    mise install
    mise reshim
)

if [[ "$SKIP_SKILLS" -eq 0 ]]; then
    cd "$HOME"
    export DISABLE_TELEMETRY=1
    run_skills() { mise exec -- skills "$@" </dev/null; }

    run_skills add "$DIR/skills" --skill rahil rabbit-holes \
        --global --agent codex claude-code cursor --yes

    while IFS=$'\t' read -r name source selection; do
        [[ -z "$name" || "$name" == \#* ]] && continue
        run_skills add "$source" --skill "${selection:-$name}" \
            --global --agent codex claude-code cursor --yes
    done < "$DIR/skills/upstream.tsv"
fi

# Verify synced state
for tool in git gh jq rg mise uv starship codex claude cursor-agent; do
    command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done

node_path="$(env -i PATH=/usr/bin:/bin:/usr/sbin:/sbin /bin/zsh -lc 'cd "$HOME" && node -p process.execPath')"
case "$node_path" in
    "${XDG_DATA_HOME:-$HOME/.local/share}"/mise/installs/node/*/bin/node) ;;
    *) echo "Node did not resolve through mise: $node_path" >&2; exit 1 ;;
esac

for target in "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md" "$HOME/.cursor/rules/defaults.mdc"; do
    [[ "$(readlink "$target")" == "$DIR/AGENTS.md" ]] || { echo "Bad symlink: $target" >&2; exit 1; }
done

for name in rahil rabbit-holes; do
    cmp "$DIR/skills/$name/SKILL.md" "$HOME/.agents/skills/$name/SKILL.md"
    cmp "$DIR/skills/$name/SKILL.md" "$HOME/.claude/skills/$name/SKILL.md"
done
[[ -x "$HOME/.agents/skills/rahil/scripts/loc.sh" ]] || { echo "loc.sh not executable" >&2; exit 1; }

while IFS=$'\t' read -r name _ _; do
    [[ -z "$name" || "$name" == \#* ]] && continue
    [[ -f "$HOME/.agents/skills/$name/SKILL.md" && -f "$HOME/.claude/skills/$name/SKILL.md" ]] || {
        echo "Missing upstream skill: $name" >&2; exit 1
    }
done < "$DIR/skills/upstream.tsv"

echo "Synced and verified."

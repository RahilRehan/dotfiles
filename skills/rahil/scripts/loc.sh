#!/usr/bin/env bash
# Net lines changed per top-level component, code vs tests, against one or more bases.
# Counts committed and uncommitted tracked changes plus untracked text files. Read-only.
# Usage: /path/to/loc.sh [base-ref ...]   (run from inside the target git repo)
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

if [ $# -eq 0 ]; then
  for cand in origin/main origin/master main master; do
    if git rev-parse --verify --quiet "$cand" >/dev/null 2>&1; then
      set -- "$cand"
      break
    fi
  done
  if [ $# -eq 0 ]; then
    echo "no default base found (tried origin/main, origin/master, main, master); pass a base ref or commit SHA" >&2
    exit 1
  fi
fi

skip='(^|/)(node_modules|dist|build|\.output|\.next|coverage|vendor)/|(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|\.lock|\.min\.(js|css)|\.snap|\.map|cdk\.context\.json)$'
test_re='(^|/)(tests?|__tests__|e2e|spec|fixtures)/|\.(test|spec)\.[A-Za-z]+$|(^|/)test_[^/]+\.py$|_test\.(py|go|rs)$'

printed=0
for base in "$@"; do
  mb=$(git merge-base "$base" HEAD 2>/dev/null) || { echo "unknown base: $base" >&2; continue; }
  printed=$((printed + 1))
  {
    git -c core.quotePath=false diff --numstat --no-renames "$mb"
    git -c core.quotePath=false ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
      if [ -f "$f" ] && [ ! -L "$f" ]; then
        adds=$(git -c core.quotePath=false diff --no-index --numstat -- /dev/null "$f" 2>/dev/null | cut -f1 || true)
        if [ -n "$adds" ]; then
          printf '%s\t0\t%s\n' "$adds" "$f"
        fi
      fi
    done
  } | awk -F'\t' -v skip="$skip" -v tre="$test_re" -v base="$base" '
    $1 == "-" { next }
    $3 ~ skip { next }
    {
      comp = ($3 ~ /\//) ? substr($3, 1, index($3, "/") - 1) : "(root)"
      kind = ($3 ~ tre) ? "tests" : "code"
      k = comp SUBSEP kind
      add[k] += $1; del[k] += $2; seen[comp] = 1
      ta[kind] += $1; td[kind] += $2
    }
    END {
      printf "\n### vs %s\n\n| Component | Code +/- | Code net | Tests +/- | Tests net |\n|---|---:|---:|---:|---:|\n", base
      n = 0; for (c in seen) list[++n] = c
      for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++) if (list[j] < list[i]) { t = list[i]; list[i] = list[j]; list[j] = t }
      for (i = 1; i <= n; i++) {
        c = list[i]; ck = c SUBSEP "code"; tk = c SUBSEP "tests"
        printf "| %s | +%d / -%d | %+d | +%d / -%d | %+d |\n", c, add[ck], del[ck], add[ck] - del[ck], add[tk], del[tk], add[tk] - del[tk]
      }
      printf "| **Total** | +%d / -%d | **%+d** | +%d / -%d | **%+d** |\n", ta["code"], td["code"], ta["code"] - td["code"], ta["tests"], td["tests"], ta["tests"] - td["tests"]
    }'
done

[ "$printed" -gt 0 ] || exit 1

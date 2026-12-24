#!/usr/bin/env bash
# Tests the generator, runs the contrast gate, regenerates every output and fails when a generated file
# differs from the committed one (modified or untracked). Run from anywhere; it works from the repository's root.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

generated=(css packages/bifrost_ui/lib/src/tokens.g.dart packages/bifrost_ui/lib/static.g.dart logos)

# CI mounts the checkout as another user; git refuses such a directory unless it is marked safe.
# The Node image has no git: there the generated files are compared with a copy taken before generating.
have_git=false
command -v git >/dev/null 2>&1 && have_git=true
if $have_git && { [ -n "${CI:-}" ] || [ "$(stat -c %u .)" != "$(id -u)" ]; }; then
  git config --global --get-all safe.directory | grep -qxF "$PWD" || git config --global --add safe.directory "$PWD"
fi

if ! $have_git; then
  pristine=$(mktemp -d)
  trap 'rm -rf "$pristine"' EXIT
  for path in "${generated[@]}"; do
    mkdir -p "$pristine/$(dirname "$path")"
    cp -r "$path" "$pristine/$path"
  done
fi

npm ci --prefix tools
npm test --prefix tools
# The gate's own line, not only its exit status: a script that silently did nothing would also exit 0.
# Its output reaches the log either way, so a failing gate names the pairs that failed.
if ! contrast=$(npm run contrast --prefix tools 2>&1); then
  echo "$contrast"
  echo "the contrast gate failed" >&2
  exit 1
fi
echo "$contrast"
if ! grep -q 'pairs, all pass' <<<"$contrast"; then
  echo "the contrast gate did not report its pairs" >&2
  exit 1
fi
npm run generate --prefix tools
npm run icons --prefix tools

if $have_git; then
  stale=$(git status --porcelain --untracked-files=all -- "${generated[@]}")
else
  # diff exits 1 on a difference, which is a finding, and 2 on trouble (a path missing), which is a failure.
  stale=""
  for path in "${generated[@]}"; do
    status=0
    found=$(diff -rq "$pristine/$path" "$path") || status=$?
    if [ "$status" -gt 1 ]; then
      echo "comparing $path failed" >&2
      exit 1
    fi
    [ -z "$found" ] || stale+="$found"$'\n'
  done
fi
if [ -n "$stale" ]; then
  echo "$stale"
  ! $have_git || git diff --stat -- "${generated[@]}"
  echo "generated files are stale: run the generator and commit" >&2
  exit 1
fi
echo "generated files are up to date"

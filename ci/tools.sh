#!/usr/bin/env bash
# Tests the generator, runs the contrast gate, regenerates every output and fails when a generated file
# differs from the committed one (modified or untracked). Run from anywhere; it works from the repository's root.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# CI mounts the checkout as another user; git refuses such a directory unless it is marked safe.
if [ -n "${CI:-}" ] || [ "$(stat -c %u .)" != "$(id -u)" ]; then
  git config --global --get-all safe.directory | grep -qxF "$PWD" || git config --global --add safe.directory "$PWD"
fi

npm ci --prefix tools
npm test --prefix tools
npm run contrast --prefix tools
npm run generate --prefix tools
npm run icons --prefix tools

generated=(css packages/bifrost_ui/lib/src/tokens.g.dart packages/bifrost_ui/lib/static.g.dart logos)
stale=$(git status --porcelain --untracked-files=all -- "${generated[@]}")
if [ -n "$stale" ]; then
  echo "$stale"
  git diff --stat -- "${generated[@]}"
  echo "generated files are stale: run the generator and commit" >&2
  exit 1
fi
echo "generated files are up to date"

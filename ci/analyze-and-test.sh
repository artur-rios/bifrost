#!/usr/bin/env bash
# Formatting, analysis and tests of the Flutter package, then of the gallery (whose tests are the golden images).
# Run from anywhere; it works from the repository's root. One command after another, never in parallel.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# shellcheck source=ci/flutter-env.sh
source ci/flutter-env.sh

for project in packages/bifrost_ui gallery; do
  echo "== $project"
  (
    cd "$project"
    flutter pub get
    dart format --output=none --set-exit-if-changed .
    flutter analyze
    flutter test
  )
done

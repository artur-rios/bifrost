#!/bin/sh
# The part of the branch policy that yggdrasil's common one does not know: a pull request from release/x.y.z into main
# must carry that version in packages/bifrost_ui/pubspec.yaml (`version:`), in the root package.json (`"version"`) and
# as a `## [x.y.z]` heading in CHANGELOG.md. It runs from the root of the pull request's head checkout, with HEAD_REF
# and BASE_REF set. Without them -- on your machine -- pass the two refs as arguments:
#   sh ci/branch-policy.sh release/0.1.0 main
# Only a pull request into main from release/<major>.<minor>.<patch> is checked; anything else is already judged by
# scripts/branch-policy.sh.
set -eu
cd "$(dirname "$0")/.."

head_ref=${1:-${HEAD_REF:-}}
base_ref=${2:-${BASE_REF:-}}

case $base_ref:$head_ref in
  main:release/[0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "'$head_ref' -> '$base_ref': nothing more to check."; exit 0 ;;
esac
version=${head_ref#release/}

status=0

pubspec=packages/bifrost_ui/pubspec.yaml
found=$(sed -n 's/^version:[[:space:]]*\([^[:space:]#]*\).*/\1/p' "$pubspec" | head -n 1)
if [ "$found" != "$version" ]; then
  echo "$pubspec has version: ${found:-<none>}, but this pull request releases $version. Set it to $version on develop (with the changelog) and cut the release branch again." >&2
  status=1
else
  echo "$pubspec says $version, as the release does."
fi

found=$(sed -n 's/^[[:space:]]*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' package.json | head -n 1)
if [ "$found" != "$version" ]; then
  echo "package.json has \"version\": \"${found:-<none>}\", but this pull request releases $version. Set it to $version on develop (with the changelog) and cut the release branch again." >&2
  status=1
else
  echo "package.json says $version, as the release does."
fi

# The version is matched literally (its dots are not wildcards); the heading may carry a date.
escaped=$(printf %s "$version" | sed 's/[.]/[.]/g')
if grep -qE "^## \[$escaped\]( - .*)?\$" CHANGELOG.md; then
  echo "CHANGELOG.md has a [$version] heading, as the release does."
else
  echo "CHANGELOG.md has no '## [$version]' heading. Add it on develop and cut the release branch again." >&2
  status=1
fi
exit $status

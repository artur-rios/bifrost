#!/usr/bin/env bash
# Downloads Geist and JetBrains Mono, verifies them and copies the files the
# repository bundles. Run it from anywhere when a font is updated; CI does not.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

geist_url="https://github.com/vercel/geist-font/releases/download/v1.10.0/geist-font-v1.10.0.zip"
geist_sha="d1d0044f445342e257e83689207d38c0ebb027906b37f353d31ffb773af13232"
jb_url="https://github.com/JetBrains/JetBrainsMono/releases/download/v2.304/JetBrainsMono-2.304.zip"
jb_sha="6f6376c6ed2960ea8a963cd7387ec9d76e3f629125bc33d1fdcd7eb7012f7bbf"

fetch() { # url sha name
  curl --fail --location --silent --show-error --output "$work/$3.zip" "$1"
  (cd "$work" && echo "$2  $3.zip" | sha256sum -c -)
  mkdir -p "$work/$3"
  unzip -q "$work/$3.zip" -d "$work/$3"
}

fetch "$geist_url" "$geist_sha" geist
fetch "$jb_url" "$jb_sha" jetbrains

web="$root/css/fonts"
ttf="$root/packages/bifrost_ui/fonts"
mkdir -p "$web" "$ttf"

for w in Regular Medium SemiBold Bold ExtraBold; do
  cp "$work/geist/geist-font/Geist/ttf/Geist-$w.ttf" "$ttf/"
  cp "$work/geist/geist-font/Geist/webfonts/Geist-$w.woff2" "$web/"
done
for w in Regular Medium; do
  cp "$work/jetbrains/fonts/ttf/JetBrainsMono-$w.ttf" "$ttf/"
  cp "$work/jetbrains/fonts/webfonts/JetBrainsMono-$w.woff2" "$web/"
done
for dir in "$web" "$ttf"; do
  cp "$work/geist/geist-font/OFL.txt" "$dir/OFL-Geist.txt"
  cp "$work/jetbrains/OFL.txt" "$dir/OFL-JetBrainsMono.txt"
done
echo "fonts written to $web and $ttf"

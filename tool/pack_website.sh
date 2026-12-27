#!/bin/sh
# Copies website/ to a folder and fills in what is only known when publishing.
#   tool/pack_website.sh OUT [address of the page] [address of the public repository]
set -eu
out=$1 page=${2:-} repo=${3:-}
mkdir -p "$out"
cp -R website/. "$out/"
# Link previews need the full address of the picture.
[ -z "$page" ] || sed -i.bak "s|content=\"og.png\"|content=\"${page%/}/og.png\"|" "$out/index.html"
[ -z "$repo" ] || sed -i.bak "s|data-repo hidden><a class=\"btn\" data-repo-link>|data-repo><a class=\"btn\" href=\"$repo#readme\">|" "$out/index.html"
rm -f "$out/index.html.bak"

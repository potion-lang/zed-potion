#!/bin/sh
# Copy the grammar's queries into the extension and point the extension at the
# grammar's last commit. Zed gets that commit from GitHub, so push it first.
# The grammar is in ../tree-sitter-potion, or in the folder given.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
grammar=${1:-"$here/../tree-sitter-potion"}
rev=$(git -C "$grammar" rev-parse HEAD)
if [ -n "$(git -C "$grammar" status --porcelain -- grammar.js src queries)" ]; then
  # New queries next to an older grammar make Zed fail to load the language.
  echo "error: $grammar has uncommitted changes; commit and push them first" >&2
  exit 1
fi
git -C "$grammar" fetch --quiet origin
if ! git -C "$grammar" merge-base --is-ancestor "$rev" origin/main; then
  echo "error: $rev is not on GitHub yet; push it first" >&2
  exit 1
fi
cp "$grammar"/queries/*.scm "$here/potion/languages/potion/"
# Only the [grammars.potion] section (up to its blank line): the other
# grammars keep their own rev.
toml="$here/potion/extension.toml"
sed "/^\[grammars\.potion\]/,/^$/s/^rev = \".*\"/rev = \"$rev\"/" "$toml" >"$toml.new"
mv "$toml.new" "$toml"
echo "potion extension -> grammar $rev"
echo "In Zed: Extensions -> Potion -> Rebuild (or reinstall the dev extension)."

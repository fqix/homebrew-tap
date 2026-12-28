#!/bin/sh
# Points Casks/theseus.rb to a release of fqix/theseus.
#
# Usage: scripts/update.sh [version, default: the latest release, which is never a draft or pre-release]
set -eu
cd "$(dirname "$0")/.."
repo=https://github.com/fqix/theseus
cask=Casks/theseus.rb

version=${1:-}
if [ -z "$version" ]; then
  url=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$repo/releases/latest")
  version=${url##*/}
fi
version=${version#v}
case "$version" in
  [0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "error: '$version' is not a version" >&2; exit 1 ;;
esac

sums=$(curl -fsSL "$repo/releases/download/v$version/SHA256SUMS")
# sum <arch> prints the checksum of the .dmg for an architecture
sum() {
  s=$(printf '%s\n' "$sums" | awk -v name="theseus-$version-macos-$1.dmg" '$2 == name || $2 == "*" name {print $1}')
  printf '%s' "$s" | grep -Eq '^[0-9a-f]{64}$' || { echo "error: SHA256SUMS of $version has no checksum for $1" >&2; exit 1; }
  printf '%s' "$s"
}
arm=$(sum arm64)
intel=$(sum amd64)

sed -E \
  -e "s/^(  version )\".*\"/\1\"$version\"/" \
  -e "s/^(  sha256 arm: +)\".*\"/\1\"$arm\"/" \
  -e "s/^( +intel: )\"[0-9a-f]{64}\"/\1\"$intel\"/" \
  "$cask" > "$cask.new"
mv "$cask.new" "$cask"
for want in "$version" "$arm" "$intel"; do
  grep -q "\"$want\"" "$cask" || { echo "error: could not write $want to $cask" >&2; exit 1; }
done
echo "$cask: $version"

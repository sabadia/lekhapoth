#!/bin/sh
# Installs the pinned Blood release into ~/.local/blood (Linux CI).
# The archive is verified against the digest below on every run, cached or not.
set -eu
version=0.0.28
case "$(uname -m)" in
x86_64) host=linux-x86_64 sum=6722f48ec0407017595c0539682077132385607710f1657e3766884a6483365b ;;
aarch64) host=linux-arm64 sum=657610f36a2c0b04148a651f2f1308f58ef304e11f2991a4b7e0ad2207db1bce ;;
*) echo "no pinned Blood archive for $(uname -m)" >&2; exit 1 ;;
esac
root="$HOME/.local"
archive="$root/blood.tar.gz"
mkdir -p "$root/blood"
[ -f "$archive" ] || curl -fsSL --retry 5 --retry-all-errors -o "$archive" \
    "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-$host.tar.gz"
echo "$sum  $archive" | sha256sum -c -
tar -xzf "$archive" -C "$root/blood"
echo "$root/blood" >>"$GITHUB_PATH"
"$root/blood/blood" --version

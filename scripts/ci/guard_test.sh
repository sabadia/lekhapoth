#!/bin/sh
# Proves guard.sh rejects each kind of forbidden content and accepts a clean tree.
set -eu
guard="$(cd "$(dirname "$0")" && pwd)/guard.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

expect() { # expect <pass|fail> <path> <content>
    rm -rf "$tmp/repo"
    mkdir -p "$tmp/repo/$(dirname "$2")"
    printf '%s\n' "$3" >"$tmp/repo/$2"
    git -C "$tmp/repo" init -q
    git -C "$tmp/repo" add -f -- "$2"
    if sh "$guard" "$tmp/repo" >/dev/null 2>&1; then got=pass; else got=fail; fi
    [ "$got" = "$1" ] || { echo "guard_test: $2: wanted $1, got $got" >&2; exit 1; }
}

expect pass main.blood 'namespace x'
expect pass .env.example 'TOKEN='
expect pass assets/icon.png 'x'
expect fail .env 'TOKEN=x'
expect fail .env.local 'TOKEN=x'
expect fail backup/site.db 'x'
expect fail data/control 'x'
expect fail upload.jpg 'x'
expect fail notes.md "$(printf -- '-----BEGIN %s-----' 'PRIVATE KEY')"
expect fail notes.md "lpak_abcdefgh1234_$(printf 'a%.0s' $(seq 1 24))"
expect fail notes.md "pylf_v1_$(printf 'a%.0s' $(seq 1 24))"
echo "guard_test: ok"

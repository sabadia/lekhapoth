#!/bin/sh
# This repository is public: fail if data, media or secrets are tracked.
# Prints file names only, never the matched text.
set -eu
cd "${1:-.}"

files=$(git ls-files |
    grep -E '(^|/)\.env($|\.)|\.(db|db-wal|db-shm|sqlite|sqlite3|dump|sql\.gz|pem|key|p12)$|(^|/)data/|\.(jpe?g|png|gif|webp|mp4|mp3|webm|pdf|epub)$' |
    grep -vE '(^|/)\.env\.example$|^assets/|^tests/fixtures/' || true)

secrets=$(git grep -lIE \
    -e 'lpak_[A-Za-z0-9]{8,}_[A-Za-z0-9_-]{20,}' \
    -e 'pylf_v[0-9]+_[A-Za-z0-9_-]{20,}' \
    -e '-----BEGIN [A-Z ]*PRIVATE KEY-----' \
    -- . ':!scripts/ci' || true)

if [ -n "$files$secrets" ]; then
    [ -z "$files" ] || printf 'forbidden files:\n%s\n' "$files" >&2
    [ -z "$secrets" ] || printf 'possible secrets in:\n%s\n' "$secrets" >&2
    exit 1
fi
echo "guard: ok"

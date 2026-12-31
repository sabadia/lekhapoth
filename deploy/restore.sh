#!/bin/sh
# Puts the databases of one backup archive back. The ones being replaced are
# kept under ~/lekhapoth/replaced/. The site is down while the files move.
# usage: restore.sh ARCHIVE.tar.gz
#
# Settings as for update.sh: LEKHAPOTH_ROOT, SYSTEMCTL.
set -eu
umask 077
root=${LEKHAPOTH_ROOT:-$HOME/lekhapoth}
[ -f "$root/env" ] && . "$root/env"
systemctl=${SYSTEMCTL:-systemctl --user}

say() { echo "restore: $*"; }

[ -n "${1:-}" ] && [ -f "$1" ] || { say "usage: restore.sh ARCHIVE.tar.gz"; exit 2; }
exec 9>"$root/update.lock"
flock -w 600 9 || { say "an update or a backup is still running"; exit 1; }

mkdir -p "$root/data" "$root/replaced"
tmp=$(mktemp -d "$root/replaced/.new.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
tar -xzf "$1" -C "$tmp" || { say "the archive cannot be read; nothing was changed"; exit 1; }
[ -f "$tmp/control.db" ] || { say "the archive holds no control.db; nothing was changed"; exit 1; }
(cd "$tmp" && find . -name '*.db') >"$tmp/list"
# Everything is checked before anything is touched.
while read -r db; do
    [ "$(sqlite3 "$tmp/$db" 'PRAGMA integrity_check' 2>/dev/null)" = ok ] || { say "$db is damaged; nothing was changed"; exit 1; }
done <"$tmp/list"

$systemctl stop lekhapoth.service
replaced=$root/replaced/$(date -u +%Y%m%dT%H%M%SZ)
while read -r db; do
    mkdir -p "$replaced/$(dirname "$db")" "$root/data/$(dirname "$db")"
    for f in "$db" "$db-wal" "$db-shm"; do
        [ ! -e "$root/data/$f" ] || mv "$root/data/$f" "$replaced/$f"
    done
    cp "$tmp/$db" "$root/data/$db"
done <"$tmp/list"
$systemctl start lekhapoth.service
say "restored; what was there before is in $replaced"

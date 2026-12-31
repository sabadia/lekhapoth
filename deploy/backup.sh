#!/bin/sh
# Copies every database while the server runs, checks the copies, packs them
# into one archive and, if a remote is set, uploads it with rclone. Run by
# lekhapoth-backup.timer.
#
# Settings, all optional: LEKHAPOTH_ROOT (default ~/lekhapoth),
# LEKHAPOTH_BACKUP_KEEP (archives kept here, default 7),
# LEKHAPOTH_BACKUP_REMOTE (an rclone path such as name:bucket/folder), RCLONE.
set -eu
umask 077
root=${LEKHAPOTH_ROOT:-$HOME/lekhapoth}
[ -f "$root/env" ] && . "$root/env"
keep=${LEKHAPOTH_BACKUP_KEEP:-7}
remote=${LEKHAPOTH_BACKUP_REMOTE:-}
rclone=${RCLONE:-rclone}

say() { echo "backup: $*"; }

case $keep in '' | *[!0-9]* | 0) say "LEKHAPOTH_BACKUP_KEEP must be a number above 0"; exit 1 ;; esac
[ -f "$root/data/control.db" ] || { say "nothing to back up"; exit 0; }
mkdir -p "$root/nightly"
# Not while an update or a restore is swapping the files.
exec 9>"$root/update.lock"
flock -w 600 9 || { say "an update is still running"; exit 1; }

stamp=$(date -u +%Y%m%dT%H%M%SZ)
tmp=$(mktemp -d "$root/nightly/.new.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/data"
(cd "$root/data" && find . -name '*.db') >"$tmp/list"
while read -r db; do
    mkdir -p "$tmp/data/$(dirname "$db")"
    sqlite3 "$root/data/$db" "VACUUM INTO '$tmp/data/$db'"
    [ "$(sqlite3 "$tmp/data/$db" 'PRAGMA integrity_check')" = ok ] || { say "the copy of $db is damaged"; exit 1; }
done <"$tmp/list"
archive=$root/nightly/$stamp.tar.gz
tar -czf "$tmp/archive" -C "$tmp/data" .
mv "$tmp/archive" "$archive"
flock -u 9
say "wrote $archive"

ls -1 "$root"/nightly/*.tar.gz | sort -r | tail -n +$((keep + 1)) | xargs -r rm -f

[ -n "$remote" ] || { say "no remote set; the only copy is on this disk"; exit 0; }
# rclone compares size and hash after copying and fails if they differ.
"$rclone" copy "$archive" "$remote/db" || { say "upload failed"; exit 1; }
# Uploaded files are never changed, so copying adds only what is new.
"$rclone" copy "$root/data" "$remote/media" --filter '+ tenants/*/media/**' --filter '- *' ||
    { say "media upload failed"; exit 1; }
say "uploaded to the remote"

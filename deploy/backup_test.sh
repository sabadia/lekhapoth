#!/bin/sh
# Backs up made-up tenants, changes them, restores, and checks what came back,
# with a stand-in for rclone and systemctl. Linux only.
# usage: backup_test.sh <binary>
set -eu
bin=$1
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
root=$work/root
export LEKHAPOTH_ROOT="$root" LEKHAPOTH_BACKUP_KEEP=2
export SYSTEMCTL="$work/systemctl" RCLONE="$work/rclone"
fail() { echo "backup_test: $1"; exit 1; }

printf '#!/bin/sh\necho "$1" >>"%s"\n' "$work/systemctl.log" >"$SYSTEMCTL"
# copy SOURCE DESTINATION [filters]: enough of rclone for a local folder.
cat >"$RCLONE" <<'CTL'
#!/bin/sh
[ -z "${RCLONE_FAILS:-}" ] || exit 1
mkdir -p "$3"
if [ -f "$2" ]; then cp "$2" "$3/"; fi
CTL
chmod +x "$SYSTEMCTL" "$RCLONE"

mkdir -p "$root/data"
"$bin" tenant add "$root/data" one general one.localhost Before >/dev/null
site=$root/data/tenants/one/site.db
mkdir -p "$(dirname "$site")"
name() { sqlite3 "$root/data/control.db" "SELECT name FROM tenants WHERE id = 'one'"; }
sqlite3 "$site" "CREATE TABLE marker (v TEXT); INSERT INTO marker VALUES ('before')"

sh "$here/backup.sh" >/dev/null || fail "the backup failed"
first=$(ls -1 "$root"/nightly/*.tar.gz)
[ "$(stat -c %a "$first")" = 600 ] || fail "the archive is readable by others"
[ ! -e "$work/remote" ] || fail "uploaded with no remote set"

sqlite3 "$root/data/control.db" "UPDATE tenants SET name = 'After' WHERE id = 'one'"
sqlite3 "$site" "UPDATE marker SET v = 'after'"

sh "$here/restore.sh" "$first" >/dev/null || fail "the restore failed"
[ "$(name)" = Before ] || fail "control.db did not come back"
[ "$(sqlite3 "$site" 'SELECT v FROM marker')" = before ] || fail "site.db did not come back"
[ "$(sqlite3 "$root"/replaced/*/tenants/one/site.db 'SELECT v FROM marker')" = after ] || fail "the replaced data was not kept"
[ "$(cat "$work/systemctl.log")" = "stop
start" ] || fail "the server was not stopped and started"

# A damaged archive changes nothing.
: >"$work/systemctl.log"
head -c 100 "$first" >"$work/damaged.tar.gz"
if sh "$here/restore.sh" "$work/damaged.tar.gz" >/dev/null 2>&1; then fail "a damaged archive was accepted"; fi
[ "$(name)" = Before ] || fail "a damaged archive changed data"
[ ! -s "$work/systemctl.log" ] || fail "a damaged archive stopped the server"

# Neither does a readable archive holding a damaged database.
mkdir "$work/bad"
printf 'this is not a database, but it is long enough to look like a header to sqlite' >"$work/bad/control.db"
tar -czf "$work/bad.tar.gz" -C "$work/bad" control.db
if sh "$here/restore.sh" "$work/bad.tar.gz" >/dev/null 2>&1; then fail "a damaged database was accepted"; fi
[ "$(name)" = Before ] || fail "a damaged database changed data"
[ ! -s "$work/systemctl.log" ] || fail "a damaged database stopped the server"

sleep 1
LEKHAPOTH_BACKUP_REMOTE="$work/remote" sh "$here/backup.sh" >/dev/null || fail "the second backup failed"
[ "$(ls -1 "$work/remote/db" | wc -l)" = 1 ] || fail "nothing was uploaded"
sleep 1
if RCLONE_FAILS=1 LEKHAPOTH_BACKUP_REMOTE="$work/remote" sh "$here/backup.sh" >/dev/null; then fail "a failed upload passed"; fi
[ "$(ls -1 "$root"/nightly/*.tar.gz | wc -l)" = 2 ] || fail "old archives were not pruned"
[ ! -e "$first" ] || fail "the oldest archive was not the one pruned"
echo "backup_test: ok"

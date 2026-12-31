#!/bin/sh
# Installs the newest release: verifies it, backs up every database, switches,
# health-checks every tenant, and puts the old version and data back if a tenant
# that worked before no longer answers. Run by lekhapoth-update.timer.
#
# Settings, all optional: LEKHAPOTH_ROOT (default ~/lekhapoth), LEKHAPOTH_BIND,
# LEKHAPOTH_PORT, LEKHAPOTH_RELEASES (where releases are), SYSTEMCTL.
set -eu
umask 077
root=${LEKHAPOTH_ROOT:-$HOME/lekhapoth}
[ -f "$root/env" ] && . "$root/env"
bind=${LEKHAPOTH_BIND:-127.0.0.1}
port=${LEKHAPOTH_PORT:-8790}
releases=${LEKHAPOTH_RELEASES:-https://github.com/sabadia/lekhapoth/releases}
systemctl=${SYSTEMCTL:-systemctl --user}
keep=5

say() { echo "update: $*"; }

case $(uname -m) in
x86_64) arch=x86_64 ;;
aarch64) arch=arm64 ;;
*) say "unsupported machine"; exit 1 ;;
esac

mkdir -p "$root/releases" "$root/data" "$root/backups"
exec 9>"$root/update.lock"
flock -n 9 || { say "already running"; exit 0; }

# The newest tag is where /latest redirects to.
if [ -n "${1:-}" ]; then
    tag=$1
else
    tag=$(curl -fsS -o /dev/null -w '%{redirect_url}' "$releases/latest")
    tag=${tag##*/}
fi
case $tag in v[0-9]*.[0-9]*.[0-9]*) ;; *) say "no usable release tag"; exit 1 ;; esac
case $tag in *[!v0-9.]*) say "no usable release tag"; exit 1 ;; esac

previous=$(readlink "$root/current" 2>/dev/null || true)
[ "$previous" = "releases/$tag" ] && exit 0
# A release that failed here once is not retried until someone removes the mark.
[ -e "$root/failed-$tag" ] && exit 0

tmp=$(mktemp -d "$root/releases/.new.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
archive=lekhapoth-linux-$arch.tar.gz
curl -fsSL -o "$tmp/$archive" "$releases/download/$tag/$archive"
curl -fsSL -o "$tmp/sums" "$releases/download/$tag/SHA256SUMS-$arch.txt"
(cd "$tmp" && sha256sum -c sums >/dev/null) || { say "checksum mismatch for $tag"; exit 1; }
mkdir "$tmp/out"
tar -xzf "$tmp/$archive" -C "$tmp/out"
"$tmp/out/lekhapoth" version >/dev/null || { say "$tag does not run on this machine"; : >"$root/failed-$tag"; exit 1; }
rm -rf "$root/releases/$tag"
mv "$tmp/out" "$root/releases/$tag"

# Hosts of tenants that are meant to answer, and which of them do now.
hosts() {
    [ -f "$root/data/control.db" ] || return 0
    sqlite3 "$root/data/control.db" "SELECT h.hostname FROM hosts h JOIN tenants t ON t.id = h.tenant_id WHERE t.status = 'active' AND h.kind = 'site' ORDER BY h.hostname"
}
# Every interface includes loopback.
[ "$bind" = 0.0.0.0 ] && bind=127.0.0.1
answers() { curl -fsS -m 5 -o /dev/null -H "Host: $1" "http://$bind:$port/healthz" 2>/dev/null; }
# Waits for the server, then succeeds only if every host given answers.
healthy() {
    tries=0
    for h in $1; do
        until answers "$h"; do
            tries=$((tries + 1))
            [ "$tries" -ge 30 ] && { say "a tenant does not answer"; return 1; }
            sleep 1
        done
    done
}

working=""
for h in $(hosts); do
    if answers "$h"; then working="$working $h"; fi
done

# Stopped first, so that nothing written after the backup can be lost in a rollback.
[ -n "$previous" ] && $systemctl stop lekhapoth.service
backup=$root/backups/$(date -u +%Y%m%dT%H%M%SZ)-$tag
mkdir -p "$backup"
(cd "$root/data" && find . -name '*.db') | while read -r db; do
    mkdir -p "$backup/$(dirname "$db")"
    sqlite3 "$root/data/$db" "VACUUM INTO '$backup/$db'"
done || { say "backup failed; keeping the current version"; [ -n "$previous" ] && $systemctl start lekhapoth.service; exit 1; }

ln -sfn "releases/$tag" "$root/current"
$systemctl start lekhapoth.service

if healthy "$working"; then
    say "now running $tag"
else
    say "$tag failed; rolling back"
    : >"$root/failed-$tag"
    $systemctl stop lekhapoth.service
    (cd "$backup" && find . -name '*.db') | while read -r db; do
        rm -f "$root/data/$db-wal" "$root/data/$db-shm"
        cp "$backup/$db" "$root/data/$db"
    done
    if [ -n "$previous" ]; then
        ln -sfn "$previous" "$root/current"
        $systemctl start lekhapoth.service
        healthy "$working" || say "the previous version does not answer either; look at it now"
    else
        rm -f "$root/current"
    fi
    exit 1
fi

# Keep the newest few backups and the releases that can still be run.
ls -1d "$root"/backups/* 2>/dev/null | sort -r | tail -n +$((keep + 1)) | xargs -r rm -rf
for dir in "$root"/releases/v*; do
    name=releases/${dir##*/}
    [ "$name" = "releases/$tag" ] || [ "$name" = "$previous" ] || rm -rf "$dir"
done

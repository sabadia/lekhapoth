#!/bin/sh
# Runs update.sh against made-up releases: a first install, an upgrade, a broken
# release that must be rolled back, and a tampered one. Linux only.
# usage: update_test.sh <binary> <assets-dir>
set -eu
bin=$1
assets=$2
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
export LEKHAPOTH_ROOT="$work/root" LEKHAPOTH_PORT=8097 LEKHAPOTH_BIND=127.0.0.1 LEKHAPOTH_RELEASES="file://$work/releases"
export SYSTEMCTL="$work/systemctl"
trap '"$SYSTEMCTL" stop x; rm -rf "$work"' EXIT
fail() { echo "update_test: $1"; exit 1; }
case $(uname -m) in x86_64) arch=x86_64 ;; *) arch=arm64 ;; esac

cat >"$SYSTEMCTL" <<CTL
#!/bin/sh
case \$1 in
start) LEKHAPOTH_ASSETS="$work/root/current/assets" "$work/root/current/lekhapoth" serve "$work/root/data" 8097 >>"$work/server.log" 2>&1 9>&- & echo \$! >"$work/pid" ;;
stop) [ -f "$work/pid" ] && kill "\$(cat "$work/pid")" 2>/dev/null; rm -f "$work/pid"; sleep 1 ;;
esac
CTL
chmod +x "$SYSTEMCTL"

release() { # tag, program
    dir="$work/releases/download/$1"
    mkdir -p "$dir" "$work/pack"
    rm -rf "$work/pack/assets" "$work/pack/lekhapoth"
    cp -R "$assets" "$work/pack/assets"
    cp "$2" "$work/pack/lekhapoth"
    tar -czf "$dir/lekhapoth-linux-$arch.tar.gz" -C "$work/pack" lekhapoth assets
    (cd "$dir" && sha256sum "lekhapoth-linux-$arch.tar.gz" >"SHA256SUMS-$arch.txt")
}
get() { curl -fsS -m 5 -H "Host: one.localhost" "http://127.0.0.1:8097/healthz"; }

release v1.0.0 "$bin"
mkdir -p "$work/root/data"
"$bin" tenant add "$work/root/data" one general one.localhost One >/dev/null
sh "$here/update.sh" v1.0.0 || fail "the first install failed"
sleep 2
[ "$(get)" = "ok one" ] || fail "the first install does not serve"

release v1.0.1 "$bin"
sh "$here/update.sh" v1.0.1 || fail "the upgrade failed"
[ "$(readlink "$work/root/current")" = releases/v1.0.1 ] || fail "not upgraded"

# Runs `version`, then dies when asked to serve.
printf '#!/bin/sh\n[ "$1" = version ] && exit 0\nexit 1\n' >"$work/broken"
chmod +x "$work/broken"
release v1.0.2 "$work/broken"
if sh "$here/update.sh" v1.0.2; then fail "a broken release was accepted"; fi
[ "$(readlink "$work/root/current")" = releases/v1.0.1 ] || fail "not rolled back"
[ "$(get)" = "ok one" ] || fail "nothing serves after the rollback"
[ -e "$work/root/failed-v1.0.2" ] || fail "the broken release is not marked"
sh "$here/update.sh" v1.0.2 || fail "a marked release should be skipped"

release v1.0.3 "$bin"
echo x >>"$work/releases/download/v1.0.3/lekhapoth-linux-$arch.tar.gz"
if sh "$here/update.sh" v1.0.3; then fail "a tampered archive was accepted"; fi
[ "$(readlink "$work/root/current")" = releases/v1.0.1 ] || fail "a tampered archive changed the version"
[ "$(get)" = "ok one" ] || fail "nothing serves after the tampered archive"
echo "update_test: ok"

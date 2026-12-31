#!/bin/sh
# Starts the built binary with two synthetic tenants and checks that each
# hostname gets its own and an unknown one gets nothing.
# usage: smoke.sh <binary> [port]
set -eu
bin=$1
port=${2:-8099}
data=$(mktemp -d)
pid=
worker=
trap '[ -z "$pid" ] || kill "$pid" 2>/dev/null || true; [ -z "$worker" ] || kill "$worker" 2>/dev/null || true; rm -rf "$data"' EXIT

"$bin" tenant add "$data" one adult one.localhost "One"
"$bin" tenant add "$data" two general two.localhost "Two" en
get() { curl -s --max-time 5 -H "Host: $1" "http://127.0.0.1:$port$2"; }
code() { curl -s --max-time 5 -o /dev/null -w '%{http_code}' -H "Host: $1" "http://127.0.0.1:$port$2"; }
fail() { echo "smoke: $1" >&2; exit 1; }

printf 'a synthetic console password\n' | "$bin" superadmin "$data" root@example.com >/dev/null || fail "no super-admin"
LEKHAPOTH_CONSOLE_HOST=console.localhost "$bin" serve "$data" "$port" &
pid=$!

i=0
until [ "$(code one.localhost /healthz)" = 200 ]; do
	i=$((i + 1))
	[ "$i" -lt 50 ] || fail "the server did not come up"
	kill -0 "$pid" 2>/dev/null || fail "the server exited"
	sleep 0.2
done

[ "$(get one.localhost /healthz)" = "ok one" ] || fail "one.localhost is not tenant one"
[ "$(get two.localhost /healthz)" = "ok two" ] || fail "two.localhost is not tenant two"
[ "$(code one.localhost /)" = 302 ] || fail "the root does not redirect"
[ "$(code one.localhost /assets/style.css)" = 200 ] || fail "the stylesheet is missing"
# A flex or grid `main` lays every page out sideways.
! get one.localhost /assets/style.css | grep -E '(^|[, ])main[ ,][^{]*\{[^}]*display: *(flex|grid)' >/dev/null || fail "main is not a block"
case $(get one.localhost /bn) in *Two*) fail "tenant one shows tenant two" ;; *One*) ;; *) fail "tenant one has no name" ;; esac
[ "$(code other.localhost /bn)" = 404 ] || fail "an unknown host was answered"
"$bin" tenant host "$data" two other.localhost >/dev/null || fail "a second hostname was refused"
[ "$(get other.localhost /healthz)" = "ok two" ] || fail "the added hostname does not reach its tenant"
[ "$(code one.localhost /en/library/lists/favorites)" = 302 ] || fail "a signed-out reader is not sent to sign in from a list"
[ "$(curl -s --max-time 5 -o /dev/null -w '%{http_code}' -H "Host: one.localhost" -H "Origin: http://one.localhost" -d slug=x "http://127.0.0.1:$port/en/library/save")" = 303 ] || fail "a library form is not routed"
grep -q '"tenant":"two"' "$data/logs/serve.log" || fail "no request was logged"
! grep -q 'localhost' "$data/logs/serve.log" || fail "the log holds a hostname"
# A second process on the same databases, while the server has them open.
"$bin" worker "$data" &
worker=$!
i=0
until grep -q '"kind":"cleanup"' "$data/logs/worker.log" 2>/dev/null; do
	i=$((i + 1))
	[ "$i" -lt 50 ] || fail "the worker ran no job"
	sleep 0.2
done
grep -q '"level":"info"' "$data/logs/worker.log" || fail "the worker's job failed"
[ "$(code one.localhost /bn)" = 200 ] || fail "the server stopped answering beside the worker"
printf '# Synthetic terms\n' >"$data/terms.md"
"$bin" tenant page "$data" one terms en "$data/terms.md" >/dev/null || fail "a page could not be written"
case $(get one.localhost /en/terms) in *"Synthetic terms"*) ;; *) fail "the written page is not served" ;; esac
[ "$(get console.localhost /healthz)" = "ok console" ] || fail "the console does not answer on its host"
[ "$(code console.localhost /en/signin)" = 200 ] || fail "the console has no sign-in page"
[ "$(code console.localhost /en/series)" = 302 ] || fail "the console serves a reader page"
[ "$(code one.localhost /en/accounts)" = 404 ] || fail "a tenant serves the console"
[ "$(curl -s --max-time 10 -o /dev/null -w '%{http_code}' -H "Host: console.localhost" -H "Origin: http://console.localhost" -d 'email=root%40example.com&password=a+synthetic+console+password' "http://127.0.0.1:$port/en/signin")" = 303 ] || fail "the super-admin cannot sign in"
echo "smoke: ok"

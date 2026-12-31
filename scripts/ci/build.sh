#!/bin/sh
# Builds the binary, runs it, and packages it. CI and releases both use this, so
# a broken release build fails on the pull request.
# usage: build.sh <arch>   (writes lekhapoth-linux-<arch>.tar.gz and its SHA-256)
set -eu
arch=$1
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
export BLOOD_CPU=generic # the server's CPU may be older than the runner's
blood build lekhapoth.main -o "$out/lekhapoth"
"$out/lekhapoth" version
sh "$(dirname "$0")/smoke.sh" "$out/lekhapoth"
tar -czf "lekhapoth-linux-$arch.tar.gz" -C "$out" lekhapoth
sha256sum "lekhapoth-linux-$arch.tar.gz" >"SHA256SUMS-$arch.txt"

#!/bin/sh
# Sets the server up for the current user, without root. Safe to run again.
# usage: sh deploy/install.sh   (from a checkout or a copy of deploy/)
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=${LEKHAPOTH_ROOT:-$HOME/lekhapoth}
for tool in curl sqlite3 flock sha256sum; do
    command -v "$tool" >/dev/null || { echo "install: $tool is missing"; exit 1; }
done
mkdir -p "$root/data" "$HOME/.config/systemd/user"
chmod 700 "$root" "$root/data"
command -v msmtp >/dev/null || echo "install: msmtp is missing, so no email will be sent (apt install msmtp)"
install -m 700 "$here/update.sh" "$here/backup.sh" "$here/restore.sh" "$root/"
install -m 644 "$here"/lekhapoth.service "$here"/lekhapoth-worker.service "$here"/lekhapoth-update.service "$here"/lekhapoth-update.timer "$here"/lekhapoth-backup.service "$here"/lekhapoth-backup.timer "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable lekhapoth.service
systemctl --user enable --now lekhapoth-update.timer lekhapoth-backup.timer
loginctl show-user "$(id -un)" -p Linger | grep -q yes || echo "install: run 'sudo loginctl enable-linger $(id -un)' so it runs while you are logged out"
echo "installed; the timer fetches the newest release, or run $root/update.sh now"

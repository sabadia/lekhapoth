# Deployment

The server pulls its own releases, so GitHub holds no key to it. It runs as systemd user units; no root, Docker or database server.

```sh
sh deploy/install.sh
~/lekhapoth/update.sh            # first release, without waiting for the timer
~/lekhapoth/current/lekhapoth tenant add ~/lekhapoth/data ID adult HOSTNAME NAME
~/lekhapoth/current/lekhapoth tenant host ~/lekhapoth/data ID ANOTHER_HOSTNAME   # no restart needed
~/lekhapoth/current/lekhapoth tenant indexing ~/lekhapoth/data ID off   # for a preview copy
~/lekhapoth/current/lekhapoth tenant page ~/lekhapoth/data ID terms en terms.md   # about, terms, privacy; bn, en
```

Needs `curl`, `sqlite3`, `flock` and `sha256sum`.

## Settings

`~/lekhapoth/env`, one `NAME=value` per line:

| Name | Default | |
|---|---|---|
| `LEKHAPOTH_BIND` | `127.0.0.1` | The address to listen on; `0.0.0.0` for every interface |
| `LEKHAPOTH_PORT` | `8790` | |
| `LEKHAPOTH_CONSOLE_HOST` | none | The hostname of the platform console; it must not be a tenant's |

If `cloudflared` runs on the host, keep the default and point the tunnel at `http://127.0.0.1:8790`. If it runs in a Docker network, set `LEKHAPOTH_BIND` to that network's gateway (`docker network inspect NAME`) and point the tunnel there. Containers on that network can then reach the server and are trusted to say who the visitor is. With `0.0.0.0`, so is every machine that can reach the port: it can dodge the API rate limit by sending its own `CF-Connecting-IP`. Firewall the port if the network is not yours.

## Platform console

The super-admin manages tenants, hostnames, ratings, suspensions, quotas, owners and multi-tenant accounts on a hostname of its own. Point that hostname at the server like any other, add `LEKHAPOTH_CONSOLE_HOST=console.example.com` to `~/lekhapoth/env`, restart the service, and create the super-admin. The password is read from standard input, 12 to 128 characters:

```sh
read -rs P && printf '%s\n' "$P" | ~/lekhapoth/current/lekhapoth superadmin ~/lekhapoth/data you@example.com; unset P
```

Running it again for the same address sets a new password. Without `LEKHAPOTH_CONSOLE_HOST` there is no console. A hostname that is both the console's and a tenant's answers 503.

The storage quota is recorded and shown; nothing enforces it yet.

## Updates and rollback

Every 15 minutes `update.sh` looks for a new release. It checks the archive's SHA-256, stops the server, copies every database with `VACUUM INTO` to `~/lekhapoth/backups/`, switches, and asks each tenant for `/healthz`. If a tenant that answered before does not, it restores the previous version and databases and marks the release with `failed-vX.Y.Z`; delete that file to try it again. The site is down for a few seconds during an update.

These copies are taken around an update; the daily backup is separate.

## Backups

Once a day `backup.sh` copies every database while the server runs, runs
`PRAGMA integrity_check` on each copy and packs them into
`~/lekhapoth/nightly/<time>.tar.gz`. The newest 7 are kept
(`LEKHAPOTH_BACKUP_KEEP`). Run it by hand with `~/lekhapoth/backup.sh`; a
failure shows in `systemctl --user status lekhapoth-backup`.

Those archives are on the same disk as the data. To copy them elsewhere,
install `rclone`, configure a remote yourself (`rclone config`) and add
`LEKHAPOTH_BACKUP_REMOTE=name:bucket/folder` to `~/lekhapoth/env`. Archives go
to `folder/db`, uploaded media to `folder/media`. The script deletes nothing on
the remote; set a lifecycle rule there. The databases hold addresses and
password hashes, so use an `rclone crypt` remote.

To restore:

```sh
~/lekhapoth/restore.sh ~/lekhapoth/nightly/<time>.tar.gz
```

Every database in the archive is checked before the server is stopped. The
files being replaced are moved to `~/lekhapoth/replaced/<time>/`; delete them
when you are satisfied. A tenant added after the backup keeps its files but is
no longer listed, because `control.db` goes back too.

## Sign-in

Readers register and sign in at `/bn/signin` and `/en/signin`. A tenant turns
registration off with the setting `feature.registration` = `false` (no screen
for it yet). Two passwords are checked at a time, on their own threads, so
pages keep being served meanwhile. A sign-in costs ten tries of the
per-visitor budget, and each address has its own budget as well.

## Worker

`lekhapoth worker DATA_DIR` runs queued jobs: account deletion and a daily
tidying of expired sessions, email links and old jobs. `lekhapoth-worker.service`
starts and stops with `lekhapoth.service`. An installation made before the
worker existed needs `sh deploy/install.sh` once more, then
`systemctl --user restart lekhapoth.service`. Its log is `data/logs/worker.log`.

## Email

Sign-up confirmation and password reset are sent by the worker through `msmtp`
(`apt install msmtp`; answer No to AppArmor support). Put the settings in
`~/lekhapoth/mail.env`, mode 600, then restart `lekhapoth.service`:

```
APP_EMAIL_BACKEND=smtp
APP_EMAIL_FROM="Name <noreply@example.com>"
APP_SMTP_HOST=smtp.example.com
APP_SMTP_PORT=587
APP_SMTP_USER=...
APP_SMTP_PASSWORD=...
```

Without them the worker says so at start and queued messages fail after five
tries. No `msmtp` configuration file is used.

## Offline reading

A chapter has a "Save for offline" button. It keeps a copy of the chapter text
only, up to 5 chapters, on the reader's device; the service worker stores no
page the server sends. Browsers allow this only over HTTPS.

## Admin

Register on the tenant's own site, then on the server:

```sh
~/lekhapoth/current/lekhapoth user owner ~/lekhapoth/data ID you@example.org
```

The admin is at `/bn/admin` and `/en/admin`. An owner can give others a role
below their own; a role never carries a permission its maker lacks, and the
owner role can only be given from the command line.

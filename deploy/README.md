# Deployment

The server pulls its own releases, so GitHub holds no key to it. It runs as systemd user units; no root, Docker or database server.

```sh
sh deploy/install.sh
~/lekhapoth/update.sh            # first release, without waiting for the timer
~/lekhapoth/current/lekhapoth tenant add ~/lekhapoth/data ID adult HOSTNAME NAME
~/lekhapoth/current/lekhapoth tenant host ~/lekhapoth/data ID ANOTHER_HOSTNAME   # no restart needed
~/lekhapoth/current/lekhapoth tenant indexing ~/lekhapoth/data ID off   # for a preview copy
```

Needs `curl`, `sqlite3`, `flock` and `sha256sum`.

## Settings

`~/lekhapoth/env`, one `NAME=value` per line:

| Name | Default | |
|---|---|---|
| `LEKHAPOTH_BIND` | `127.0.0.1` | The address to listen on; `0.0.0.0` for every interface |
| `LEKHAPOTH_PORT` | `8790` | |

If `cloudflared` runs on the host, keep the default and point the tunnel at `http://127.0.0.1:8790`. If it runs in a Docker network, set `LEKHAPOTH_BIND` to that network's gateway (`docker network inspect NAME`) and point the tunnel there. Containers on that network can then reach the server and are trusted to say who the visitor is. With `0.0.0.0`, so is every machine that can reach the port: it can dodge the API rate limit by sending its own `CF-Connecting-IP`. Firewall the port if the network is not yours.

## Updates and rollback

Every 15 minutes `update.sh` looks for a new release. It checks the archive's SHA-256, stops the server, copies every database with `VACUUM INTO` to `~/lekhapoth/backups/`, switches, and asks each tenant for `/healthz`. If a tenant that answered before does not, it restores the previous version and databases and marks the release with `failed-vX.Y.Z`; delete that file to try it again. The site is down for a few seconds during an update.

The backups are on the same disk as the data. Copy them elsewhere to survive the disk.

## Sign-in

Readers register and sign in at `/bn/signin` and `/en/signin`. A tenant turns
registration off with the setting `feature.registration` = `false` (no screen
for it yet). Two passwords are checked at a time, on their own threads, so
pages keep being served meanwhile. A sign-in costs ten tries of the
per-visitor budget, and each address has its own budget as well.

## Admin

Register on the tenant's own site, then on the server:

```sh
~/lekhapoth/current/lekhapoth user owner ~/lekhapoth/data ID you@example.org
```

The admin is at `/bn/admin` and `/en/admin`. An owner can give others a role
below their own; a role never carries a permission its maker lacks, and the
owner role can only be given from the command line.

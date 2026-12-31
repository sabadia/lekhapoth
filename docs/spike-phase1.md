# Phase 1 spike: can Blood run this site?

**Verdict: go**, with the design changes below. One target was missed (password check time).

Measured on 2026-12-31 with Blood 0.0.28 and a throwaway server: two hostnames, two SQLite files, 300 synthetic Bangla chapters each, rendered from Markdown. The spike code is not part of this repository.

## Machines

| Name | Hardware |
|---|---|
| Production | Intel Atom Z3735F (4 cores, 1.33 GHz, no AVX2), 2 GB RAM, Debian 13 |
| Test | x86_64, 16 cores, 30 GB; runs in a container capped at 1 GB and 2 CPUs |

## Results

| Check | Test machine | Production |
|---|---|---|
| Server memory, idle | 11 MB | 9 MB |
| Server memory, peak with two password checks running | 142 MB | 140 MB |
| Page latency, 50 concurrent (p95) | 2 ms | 29 ms |
| Page latency during logins (p95) | 7 ms | 40 ms |
| Argon2id check (64 MiB, 3 passes, 4 lanes) | 58-76 ms | 895-910 ms (**target was 500 ms**) |
| One login request, nothing else running | 83 ms | 899 ms |

Test-machine figures use the portable build (`BLOOD_CPU=generic`) except the 58 ms, which is a native build. On production the load generator (`curl`) shared the four cores with the server, over loopback. Throughput there was not measured.

| Check | Result |
|---|---|
| Unknown hostname | 404; each known host reads only its own database |
| Upload, oversize upload, range request | 201 with identical bytes, 413, 206 with the right slice |
| `kill -9` during writes (3 runs, about 295,000 commits each, `synchronous=FULL`) | every acknowledged row present, integrity check ok. Power loss was not tested |
| `VACUUM INTO` backup during nonstop writes | 15 of 15 finished and passed the integrity check |
| Stock `sqlite3` reading a file written by `bsqlite` | ok |
| Argon2id output against the old site's library | identical bytes for the same input |
| Log export to Logfire over Blood's TLS | on Linux, reached Logfire, which answered 401 to a fake token; later, from macOS, one synthetic log with a real write token was accepted. A real token has not been tried from Linux |

## What changes in the design

1. **Build with `BLOOD_CPU=generic`.** A native build stops with `Illegal instruction` on a CPU without AVX2. The portable build, and the published v0.1.1 binary, run on an emulated one. The release script already sets it.
2. **The server is one thread.** Anything slow blocks every tenant, so password checks run on a worker pool through `http.Exchange`, not `http.App`.
3. **`std.crypto.argon2id` replaces `crypto.awslc`.** It is faster here (72 ms against 100 ms on an Apple laptop) and drops a C dependency that also failed to link on macOS without setting `SDKROOT`.
4. **Uploads are sent in chunks.** `http` does not spool request bodies to disk yet; they are held in memory.
5. **Backups use `VACUUM INTO`, not `.backup`.** `.backup` restarts after every write from another process: with a writer running nonstop it had not finished after 10 minutes.
6. **One database handle per tenant, using `bsqlite` directly.** The `sql` layers give one database per scope. `bsqlite.Database` is linear, so it is held in `Shared<Mutex<..>>`.

## Not verified

- Password checks with cheaper parameters.
- Time to open a large database (`bsqlite` checks the whole file when it opens for writing).
- Memory with many tenants; two were tried.
- Anything behind cloudflared.

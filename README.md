# lekhapoth

A multi-tenant serial-fiction reading platform in [Blood](https://github.com/anomalyco/blood), in English and Bangla. One binary with SQLite, built to run on a small server.

**Status:** early. The delivery pipeline exists; the application does not yet.

## Develop

Needs Blood 0.0.28 and Clang 16+.

```sh
blood check
blood test
blood build lekhapoth.main -o lekhapoth
./lekhapoth version
```

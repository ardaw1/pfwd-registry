# pfwd-registry

Track local port forwards in one JSON registry. `pfwd` checks the name and the
local port before it writes an entry, so a second `api` on 8080 fails early.

## Quick start

```sh
./bin/pfwd init
./bin/pfwd add --name api --local 8080 --remote 3000
./bin/pfwd list
```

Defaults live in `conf/pfwd.yml`; override the registry path with
`PFWD_REGISTRY` and the config file with `PFWD_CONFIG`.

## Tests

```sh
./tests/run_tests.sh
```

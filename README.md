# pfwd-registry

Every local port forward in one JSON registry. `pfwd` writes an entry only
after it has checked the name and the local port against what is already on
file, so a second `api` on 8080 fails before it reaches your notes.

## Quick start

```sh
git clone https://github.com/ardaw1/pfwd-registry.git
cd pfwd-registry
./bin/pfwd init
./bin/pfwd add --name api --local 8080 --host 127.0.0.1 --remote 3000
./bin/pfwd list
```

## Commands

| Command | What it does |
| --- | --- |
| `pfwd init` | create the registry file and its parent directory |
| `pfwd add` | validate and append a forward |
| `pfwd rm` | drop a forward by name |
| `pfwd list` | print the registry as a table |
| `pfwd check` | re-validate names and ports, exit 1 on conflicts |

## Flags for `add`

| Flag | Default | Notes |
| --- | --- | --- |
| `--name` | required | unique label, no spaces |
| `--local` | required | local port, inside `port_min`..`port_max` |
| `--remote` | required | remote port on the target host |
| `--host` | `127.0.0.1` | target host |
| `--proto` | `default_proto` | `tcp` or `udp` |

## Configuration

`conf/pfwd.yml` holds the defaults:

```yaml
registry: ~/.config/pfwd/registry.json
default_proto: tcp
port_min: 1024
port_max: 65535
```

Point `PFWD_CONFIG` at another file, or `PFWD_REGISTRY` at another path.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | command succeeded |
| 2 | bad usage, missing flag, or port out of range |
| 3 | name or local port already registered |

## Sample run

```text
$ ./bin/pfwd add --name api --local 8080 --remote 3000
added api -> 127.0.0.1:3000 (local 8080)
$ ./bin/pfwd add --name web --local 8080 --remote 5000
pfwd: local port already registered: 8080
$ ./bin/pfwd list
NAME         LOCAL  HOST             REMOTE  PROTO
api          8080   127.0.0.1        3000    tcp
```

## Registry format

Entries sit under `forwards`, one object per line, so `grep` and `diff` stay
useful. Ports are plain numbers, names and hosts are strings.

## Tests

```sh
./tests/run_tests.sh
```

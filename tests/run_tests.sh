#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PFWD="${ROOT}/bin/pfwd"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

export PFWD_REGISTRY="${tmp}/registry.json"
export PFWD_CONFIG="${ROOT}/conf/pfwd.yml"

failures=0

ok() {
  printf 'ok - %s\n' "$1"
}

not_ok() {
  printf 'not ok - %s\n' "$1"
  failures=$((failures + 1))
}

expect_status() {
  local want="$1" label="$2" got=0
  shift 2
  "$@" >/dev/null 2>&1 || got=$?
  if [ "${got}" -eq "${want}" ]; then
    ok "${label}"
  else
    not_ok "${label} (want ${want}, got ${got})"
  fi
}

"${PFWD}" init >/dev/null
expect_status 0 "add first forward" "${PFWD}" add --name api --local 8080 --remote 3000
expect_status 3 "reject duplicate name" "${PFWD}" add --name api --local 8081 --remote 3001
expect_status 3 "reject duplicate local port" "${PFWD}" add --name web --local 8080 --remote 5000
expect_status 2 "reject out-of-range port" "${PFWD}" add --name bad --local 80 --remote 5000
expect_status 0 "remove forward" "${PFWD}" rm --name api
expect_status 3 "reject unknown removal" "${PFWD}" rm --name api

list_out="$("${PFWD}" list)"
case "${list_out}" in
  *"no forwards registered"*) ok "empty list message" ;;
  *) not_ok "empty list message" ;;
esac

if "${PFWD}" check >/dev/null 2>&1; then
  ok "check passes on clean registry"
else
  not_ok "check passes on clean registry"
fi

if [ "${failures}" -eq 0 ]; then
  printf 'all checks passed\n'
else
  printf '%d check(s) failed\n' "${failures}"
  exit 1
fi

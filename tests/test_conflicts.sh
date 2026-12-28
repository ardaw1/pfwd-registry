#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PFWD="${ROOT}/bin/pfwd"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

export PFWD_REGISTRY="${tmp}/registry.json"
export PFWD_CONFIG="${ROOT}/conf/pfwd.yml"

"${PFWD}" init >/dev/null
"${PFWD}" add --name db --local 5433 --remote 5432 >/dev/null

status=0
"${PFWD}" add --name db --local 5434 --remote 5432 >/dev/null 2>&1 || status=$?
if [ "${status}" -ne 3 ]; then
  printf 'expected exit 3 for duplicate name, got %s\n' "${status}" >&2
  exit 1
fi

status=0
"${PFWD}" add --name cache --local 5433 --remote 6379 >/dev/null 2>&1 || status=$?
if [ "${status}" -ne 3 ]; then
  printf 'expected exit 3 for duplicate port, got %s\n' "${status}" >&2
  exit 1
fi

printf 'conflict checks passed\n'

#!/usr/bin/env bash
# shellcheck shell=bash
# Registry primitives for pfwd: load, save, conflict checks.

REGISTRY_ROWS=()

expand_home() {
  case "$1" in
    "~/"*) printf '%s/%s\n' "${HOME}" "${1:2}" ;;
    *) printf '%s\n' "$1" ;;
  esac
}

registry_path() {
  local raw
  raw="${PFWD_REGISTRY:-$(config_get registry "~/.config/pfwd/registry.json")}"
  expand_home "${raw}"
}

registry_init() {
  local file dir
  file="$(registry_path)"
  dir="$(dirname "${file}")"
  [ -d "${dir}" ] || mkdir -p "${dir}"
  if [ ! -s "${file}" ]; then
    printf '{\n  "forwards": []\n}\n' > "${file}"
  fi
}

registry_entries() {
  local file
  file="$(registry_path)"
  [ -r "${file}" ] || return 0
  grep -E '^[[:space:]]*\{"name":' "${file}" || true
}

registry_load() {
  mapfile -t REGISTRY_ROWS < <(registry_entries)
}

entry_field() {
  local line="$1" key="$2" rest
  rest="${line#*\"${key}\": }"
  if [ "${rest}" = "${line}" ]; then
    printf '\n'
    return 0
  fi
  rest="${rest%%,*}"
  printf '%s\n' "${rest}" | tr -d '"}' 
}

entry_name() {
  entry_field "$1" name
}

name_taken() {
  local name="$1" row
  for row in "${REGISTRY_ROWS[@]}"; do
    if [ "$(entry_name "${row}")" = "${name}" ]; then
      return 0
    fi
  done
  return 1
}

local_port_taken() {
  local port="$1" row
  for row in "${REGISTRY_ROWS[@]}"; do
    if [ "$(entry_field "${row}" local)" = "${port}" ]; then
      return 0
    fi
  done
  return 1
}

registry_save() {
  local file tmp i n
  file="$(registry_path)"
  tmp="${file}.tmp"
  n=${#REGISTRY_ROWS[@]}
  {
    printf '{\n  "forwards": [\n'
    for ((i = 0; i < n; i++)); do
      if [ "${i}" -lt "$((n - 1))" ]; then
        printf '    %s,\n' "${REGISTRY_ROWS[${i}]}"
      else
        printf '    %s\n' "${REGISTRY_ROWS[${i}]}"
      fi
    done
    printf '  ]\n}\n'
  } > "${tmp}"
  mv "${tmp}" "${file}"
}

registry_add() {
  local name="$1" local_port="$2" host="$3" remote_port="$4" proto="$5" row
  row="$(printf '{"name": "%s", "local": %s, "host": "%s", "remote": %s, "proto": "%s"}' \
    "${name}" "${local_port}" "${host}" "${remote_port}" "${proto}")"
  REGISTRY_ROWS+=("${row}")
  registry_save
}

registry_remove() {
  local name="$1" row
  local kept=()
  for row in "${REGISTRY_ROWS[@]}"; do
    if [ "$(entry_name "${row}")" != "${name}" ]; then
      kept+=("${row}")
    fi
  done
  REGISTRY_ROWS=(${kept[@]+"${kept[@]}"})
  registry_save
}

registry_check() {
  local row name port names=" " ports=" " status=0
  for row in "${REGISTRY_ROWS[@]}"; do
    name="$(entry_name "${row}")"
    port="$(entry_field "${row}" local)"
    case "${names}" in
      *" ${name} "*) printf 'duplicate name: %s\n' "${name}" >&2; status=1 ;;
    esac
    case "${ports}" in
      *" ${port} "*) printf 'duplicate local port: %s\n' "${port}" >&2; status=1 ;;
    esac
    names="${names}${name} "
    ports="${ports}${port} "
  done
  return "${status}"
}

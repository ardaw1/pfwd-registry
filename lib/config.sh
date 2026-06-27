#!/usr/bin/env bash
# shellcheck shell=bash
# Minimal reader for the pfwd YAML defaults file.

config_file() {
  printf '%s\n' "${PFWD_CONFIG:-${PFWD_ROOT:-.}/conf/pfwd.yml}"
}

config_get() {
  local key="$1" fallback="$2" file line value
  file="$(config_file)"
  if [ ! -r "${file}" ]; then
    printf '%s\n' "${fallback}"
    return 0
  fi
  while IFS= read -r line; do
    case "${line}" in
      ''|'#'*) continue ;;
      "${key}":*)
        value="${line#*:}"
        value="${value%%#*}"
        value="${value#"${value%%[![:space:]]*}"}"
        value="${value%"${value##*[![:space:]]}"}"
        if [ -n "${value}" ]; then
          printf '%s\n' "${value}"
          return 0
        fi
        ;;
    esac
  done < "${file}"
  printf '%s\n' "${fallback}"
}

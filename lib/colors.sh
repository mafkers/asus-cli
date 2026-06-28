#!/usr/bin/env bash

if [[ -t 1 ]] && [[ "${NO_COLOR:-0}" != "1" ]]; then
  ASUS_USE_COLOR=1
else
  ASUS_USE_COLOR=0
fi

if [[ "$ASUS_USE_COLOR" -eq 1 ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_RED=$'\033[31m'
  C_GREEN=$'\033[32m'
  C_YELLOW=$'\033[33m'
  C_BLUE=$'\033[34m'
  C_MAGENTA=$'\033[35m'
  C_CYAN=$'\033[36m'
else
  C_RESET=""
  C_BOLD=""
  C_DIM=""
  C_RED=""
  C_GREEN=""
  C_YELLOW=""
  C_BLUE=""
  C_MAGENTA=""
  C_CYAN=""
fi

c() {
  local color="$1"
  shift
  printf '%b%s%b' "$color" "$*" "$C_RESET"
}
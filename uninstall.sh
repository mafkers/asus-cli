#!/usr/bin/env bash
set -euo pipefail

PREFIX="${PREFIX:-/usr/local}"
DEST="$PREFIX/share/asus-cli"
BIN_DIR="$PREFIX/bin"
BASH_COMP_DIR="$PREFIX/share/bash-completion/completions"
ZSH_COMP_DIR="$PREFIX/share/zsh/site-functions"

run() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    "$@"
  fi
}

echo "Removing asus-cli"

run rm -f "$BIN_DIR/asus"
run rm -f "$BASH_COMP_DIR/asus"
run rm -f "$ZSH_COMP_DIR/_asus"
run rm -rf "$DEST"

echo "Removed."
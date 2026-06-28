#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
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

echo "Installing asus-cli to $DEST"

run mkdir -p "$DEST" "$BIN_DIR" "$BASH_COMP_DIR" "$ZSH_COMP_DIR"
run rm -rf "$DEST"
run mkdir -p "$DEST"

run cp -a "$REPO_ROOT/asus" "$DEST/asus"
run cp -a "$REPO_ROOT/lib" "$DEST/lib"
run cp -a "$REPO_ROOT/completions" "$DEST/completions"
run cp -a "$REPO_ROOT/systemd" "$DEST/systemd"
run cp -a "$REPO_ROOT/README.md" "$DEST/README.md"
run cp -a "$REPO_ROOT/LICENSE" "$DEST/LICENSE"

run chmod +x "$DEST/asus" "$DEST"/lib/*.sh "$REPO_ROOT/install.sh" "$REPO_ROOT/uninstall.sh"

run ln -sf "$DEST/asus" "$BIN_DIR/asus"

if [[ -f "$DEST/completions/asus.bash" ]]; then
  run cp -a "$DEST/completions/asus.bash" "$BASH_COMP_DIR/asus"
fi

if [[ -f "$DEST/completions/_asus" ]]; then
  run cp -a "$DEST/completions/_asus" "$ZSH_COMP_DIR/_asus"
fi

echo
echo "Installed."
echo "Try:"
echo "  asus help"
echo "  asus doctor"
echo "  asus battery 80"
echo "  asus mode performance"
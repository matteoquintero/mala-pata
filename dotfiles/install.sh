#!/usr/bin/env bash
# install.sh — restore the Neovim (LazyVim) setup on Ubuntu, all at once or in parts.
#
# Packaged from a macOS machine: nvim 0.11.6 (Homebrew) + a LazyVim config.
# Plugins are NOT packaged — LazyVim reinstalls them on first launch from
# lazy-lock.json (the exact pinned versions).
#
# Usage:
#   bash dotfiles/install.sh            # all: deps + nvim + config (first-time restore)
#   bash dotfiles/install.sh config     # ONLY drop the config at ~/.config/nvim
#   bash dotfiles/install.sh deps       # ONLY the system dependencies
#   bash dotfiles/install.sh nvim       # ONLY install nvim v0.11.6
#   bash dotfiles/install.sh help
#
# Each part is independent and idempotent — run just the one you need; nothing
# forces you to re-run the whole thing.
set -euo pipefail

NVIM_VERSION="v0.11.6"                 # matches the macOS source machine
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_CONFIG="$SCRIPT_DIR/nvim"
DEST_CONFIG="$HOME/.config/nvim"
TS="$(date +%Y%m%d-%H%M%S)"

install_deps() {
  echo "==> System dependencies (apt)"
  # git/curl/unzip: fetch + plugins · build-essential: treesitter compiles parsers
  # ripgrep + fd-find: LazyVim pickers · python3/venv/pip: the python plugins
  sudo apt-get update -y
  sudo apt-get install -y git curl unzip build-essential ripgrep fd-find \
    python3 python3-pip python3-venv
  # Ubuntu names the binary 'fdfind'; LazyVim expects 'fd'. Symlink it.
  mkdir -p "$HOME/.local/bin"
  if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
    ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
    echo "    linked fd -> fdfind (ensure ~/.local/bin is on PATH)"
  fi
  # python provider for the dap-python / venv-selector plugins
  python3 -m pip install --user --upgrade pynvim >/dev/null 2>&1 || \
    pipx install pynvim 2>/dev/null || \
    echo "    (install pynvim manually if the python plugins fail)"
}

install_nvim() {
  echo "==> Neovim $NVIM_VERSION (official tarball — apt's nvim is too old for LazyVim)"
  if [ "$(nvim --version 2>/dev/null | head -1)" = "NVIM $NVIM_VERSION" ]; then
    echo "    nvim $NVIM_VERSION already installed — skipping"; return
  fi
  local arch asset tmp; arch="$(uname -m)"
  case "$arch" in
    x86_64|amd64) asset="nvim-linux-x86_64" ;;
    aarch64|arm64) asset="nvim-linux-arm64" ;;
    *) echo "error: unsupported arch $arch — install nvim $NVIM_VERSION manually" >&2; exit 1 ;;
  esac
  tmp="$(mktemp -d)"
  curl -fL "https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/$asset.tar.gz" -o "$tmp/nvim.tar.gz"
  sudo rm -rf "/opt/$asset"
  sudo tar -C /opt -xzf "$tmp/nvim.tar.gz"
  sudo ln -sf "/opt/$asset/bin/nvim" /usr/local/bin/nvim
  rm -rf "$tmp"
  echo "    installed: $(nvim --version | head -1)"
}

install_config() {
  echo "==> Config -> $DEST_CONFIG"
  [ -d "$SRC_CONFIG" ] || { echo "error: config not found at $SRC_CONFIG" >&2; exit 1; }
  if [ -e "$DEST_CONFIG" ]; then
    mv "$DEST_CONFIG" "$DEST_CONFIG.bak-$TS"
    echo "    backed up existing config -> $DEST_CONFIG.bak-$TS"
  fi
  # a stale plugin/state dir fights the fresh lazy-lock restore — back it up too
  for d in "$HOME/.local/share/nvim" "$HOME/.local/state/nvim" "$HOME/.cache/nvim"; do
    [ -e "$d" ] && mv "$d" "$d.bak-$TS" && echo "    backed up $d -> $d.bak-$TS"
  done
  mkdir -p "$(dirname "$DEST_CONFIG")"
  cp -R "$SRC_CONFIG" "$DEST_CONFIG"
  echo "    copied config ($(du -sh "$DEST_CONFIG" | cut -f1)). Launch 'nvim' — LazyVim installs plugins from lazy-lock.json."
}

usage() {
  sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

case "${1:-all}" in
  all)    install_deps; install_nvim; install_config
          echo ""; echo "Done. Launch 'nvim'. Install a Nerd Font for the icons (see README).";;
  deps)   install_deps ;;
  nvim)   install_nvim ;;
  config) install_config ;;
  help|-h|--help) usage ;;
  *) echo "unknown part: $1" >&2; usage; exit 1 ;;
esac

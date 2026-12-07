#!/usr/bin/env bash
# install.sh — restore the Neovim (LazyVim) setup on Ubuntu.
#
# Packaged from a macOS machine: nvim 0.11.6 (Homebrew) + a LazyVim config.
# This installs the SAME nvim version, the system deps LazyVim needs, and drops
# the config at ~/.config/nvim. Plugins are NOT packaged — LazyVim reinstalls
# them on first launch from lazy-lock.json (the exact pinned versions).
#
# Usage:  bash dotfiles/install.sh
# Idempotent: re-running backs up an existing config and re-copies.
set -euo pipefail

NVIM_VERSION="v0.11.6"                 # matches the macOS source machine
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_CONFIG="$SCRIPT_DIR/nvim"
DEST_CONFIG="$HOME/.config/nvim"
TS="$(date +%Y%m%d-%H%M%S)"

[ -d "$SRC_CONFIG" ] || { echo "error: config not found at $SRC_CONFIG" >&2; exit 1; }

echo "==> 1/5  System dependencies (apt)"
sudo apt-get update -y
# git/curl/unzip: fetch + plugins · build-essential: treesitter compiles parsers
# ripgrep + fd-find: LazyVim pickers · python3/venv/pip: the python plugins
sudo apt-get install -y git curl unzip build-essential ripgrep fd-find \
  python3 python3-pip python3-venv

# Ubuntu names the binary 'fdfind'; LazyVim expects 'fd'. Symlink it.
mkdir -p "$HOME/.local/bin"
if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
  ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
  echo "    linked fd -> fdfind (add ~/.local/bin to PATH if it is not already)"
fi

echo "==> 2/5  Python provider (pynvim, for the dap-python / venv-selector plugins)"
python3 -m pip install --user --upgrade pynvim >/dev/null 2>&1 || \
  pipx install pynvim 2>/dev/null || \
  echo "    (could not pip-install pynvim automatically — install it manually if the python plugins fail)"

echo "==> 3/5  Neovim $NVIM_VERSION (official release tarball — apt's nvim is too old for LazyVim)"
if [ "$(nvim --version 2>/dev/null | head -1)" = "NVIM $NVIM_VERSION" ]; then
  echo "    nvim $NVIM_VERSION already installed — skipping"
else
  arch="$(uname -m)"; case "$arch" in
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
fi

echo "==> 4/5  Install the config at $DEST_CONFIG"
if [ -e "$DEST_CONFIG" ]; then
  mv "$DEST_CONFIG" "$DEST_CONFIG.bak-$TS"
  echo "    backed up existing config -> $DEST_CONFIG.bak-$TS"
fi
# a stale plugin/state dir would fight the fresh lazy-lock restore — back it up too
for d in "$HOME/.local/share/nvim" "$HOME/.local/state/nvim" "$HOME/.cache/nvim"; do
  [ -e "$d" ] && mv "$d" "$d.bak-$TS" && echo "    backed up $d -> $d.bak-$TS"
done
mkdir -p "$(dirname "$DEST_CONFIG")"
cp -R "$SRC_CONFIG" "$DEST_CONFIG"
echo "    copied config ($(du -sh "$DEST_CONFIG" | cut -f1))"

echo "==> 5/5  Done. Next steps:"
cat <<'EOF'
    - Launch:  nvim
      LazyVim bootstraps and installs every plugin at the versions pinned in
      lazy-lock.json, then Mason installs the LSP/DAP/formatter tools.
    - A Nerd Font is required for the icons. Install one and set it in your
      terminal, e.g. JetBrainsMono Nerd Font:
        https://github.com/ryanoasis/nerd-fonts/releases (download, unzip into
        ~/.local/share/fonts, then: fc-cache -f)
    - If ~/.local/bin is not on PATH, add it (the fd symlink lives there):
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
EOF

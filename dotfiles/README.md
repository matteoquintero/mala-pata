# dotfiles

Portable editor/terminal config, packaged so it can be restored on another machine.

## nvim — Neovim (LazyVim)

Captured from a macOS machine on which nvim was installed with Homebrew:

- **nvim** `v0.11.6` (Homebrew on macOS)
- **config** `nvim/` — a [LazyVim](https://www.lazyvim.org) setup (Python-focused: `dap-python`, `venv-selector`, `oil`, custom colorscheme / ui / editor). Fully portable — no hardcoded macOS paths, no secrets.

**What is packaged:** only the config source (`nvim/`, ~92K) and `lazy-lock.json` (the exact pinned plugin versions). **Not packaged:** the installed plugins (`~/.local/share/nvim`, ~600M) — LazyVim reinstalls them on first launch from `lazy-lock.json`, so you get the identical set without carrying the binaries.

### Restore on Ubuntu — the easy way

```bash
git clone git@github.com:matteoquintero/mala-pata.git
bash mala-pata/dotfiles/install.sh
nvim            # first launch: LazyVim installs all plugins at the pinned versions, then Mason installs tools
```

The script installs nvim `v0.11.6` (official release tarball — Ubuntu's `apt` nvim is too old for LazyVim), the system deps, and drops the config at `~/.config/nvim` (backing up anything already there).

**Run it in parts** — each is independent and idempotent, so you don't have to re-run everything (e.g. if nvim is already installed, just sync the config):

```bash
bash mala-pata/dotfiles/install.sh config   # only drop the config at ~/.config/nvim
bash mala-pata/dotfiles/install.sh deps      # only the system dependencies
bash mala-pata/dotfiles/install.sh nvim      # only install nvim v0.11.6
bash mala-pata/dotfiles/install.sh           # all three (first-time restore)
```

### Restore manually

1. **nvim 0.11.6** (do NOT use `apt install neovim` — it is too old):
   ```bash
   curl -fLO https://github.com/neovim/neovim/releases/download/v0.11.6/nvim-linux-x86_64.tar.gz
   sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
   sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
   ```
   (`brew install neovim` on Linux works too, if you use Homebrew.)
2. **System deps:**
   ```bash
   sudo apt-get install -y git curl unzip build-essential ripgrep fd-find python3 python3-pip python3-venv
   ln -sf "$(command -v fdfind)" ~/.local/bin/fd      # Ubuntu names it fdfind; LazyVim wants fd
   python3 -m pip install --user pynvim                # python provider for the python plugins
   ```
3. **Config:** copy `nvim/` to `~/.config/nvim` (back up any existing one first).
4. **Nerd Font** (for the icons): install e.g. JetBrainsMono Nerd Font from <https://github.com/ryanoasis/nerd-fonts/releases> into `~/.local/share/fonts`, then `fc-cache -f`, and set it in your terminal.
5. Launch `nvim` — LazyVim bootstraps and installs everything.

### Keeping it in sync

This is a snapshot. To re-capture after changing the live config:

```bash
rsync -a --delete ~/.config/nvim/ <repo>/dotfiles/nvim/   # excludes nothing it shouldn't; the config is small
```

Then commit. `lazy-lock.json` is what pins the plugin versions — commit it whenever you `:Lazy update`.

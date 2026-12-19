# Dotfiles

Fedora dotfiles tracked in-place in `$HOME` using a bare Git repo at `~/.dotfiles`.

## Setup

```bash
curl -fsSL https://raw.githubusercontent.com/mmv08/dotfiles/master/.dotfiles-meta/bootstrap.sh | bash
```

Clones the bare repo, backs up conflicting files to `~/.dotfiles-meta/backups/`, checks out dotfiles, and runs `.dotfiles-meta/install.sh`.

## Usage

```bash
# Manage tracked files
dot status
dot add ~/.config/example && dot commit -m "Add example" && dot push

# Re-run all installers (idempotent)
~/.dotfiles-meta/install.sh

# Or run an individual installer directly
~/.dotfiles-meta/install_scripts/install_rust.sh
```

## Included

- **Shell & CLI**: Zsh (Oh My Zsh, `zsh-autosuggestions`, `zsh-bat`, `zsh-syntax-highlighting`), Starship, `gh`, Tailscale, `bat`, `lsd`, `ripgrep`, `btop`, `fastfetch`
- **Languages & Tooling**: Node.js (nvm + Codex), Rust (`rustup`), Go, Foundry, Podman, C/dev tool groups
- **Apps & Editors**: VS Code, Zed, Antigravity (App + `agy` CLI), Claude Code (native), OpenCode, ChatGPT, T3 Code, Flathub apps (incl. Bitwarden, Gear Lever)
- **Desktop**: Inconsolata Nerd Font, GNOME extensions (Dash to Dock, AppIndicator, Caffeine, Astra Monitor, [Gnomeethyst](https://github.com/mmv08/gnomeethyst)), window/keybinding settings

## Layout

- `.dotfiles-meta/bootstrap.sh` — bare-repo clone/update, conflict backup, and entrypoint
- `.dotfiles-meta/install.sh` — runs all installers in `install_scripts/` and logs to `~/.dotfiles-install.log`
- `.dotfiles-meta/install_scripts/` — standalone, idempotent per-tool installers plus `dnf-packages.txt` and `flatpak-apps.txt`

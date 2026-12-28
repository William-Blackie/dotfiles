# Dotfiles

macOS dotfiles managed with [chezmoi](https://www.chezmoi.io/). The source
checkout is `~/dotfiles`. Chezmoi removes unmanaged entries directly inside
directories marked `exact_*` when applying them.

## Setup

Install [Nix](https://nixos.org/download/) first, then open a new terminal. The
package set targets Apple Silicon macOS and Linux (x86_64/aarch64).

Install chezmoi without Homebrew, then initialize over HTTPS (SSH keys may not
be available yet):

```sh
mkdir -p ~/.local/bin
curl -fsLS https://get.chezmoi.io | sh -s -- -b ~/.local/bin
export PATH="$HOME/.local/bin:$PATH"
chezmoi init https://github.com/William-Blackie/dotfiles.git \
  --source ~/dotfiles \
  --config-path ~/.config/chezmoi/chezmoi.toml
chezmoi apply
```

For an existing checkout, install Nix and run:

```sh
chezmoi init --source ~/dotfiles \
  --config-path ~/.config/chezmoi/chezmoi.toml
chezmoi apply
exec zsh -l
```

Before reading source state (including during `init --apply`), chezmoi installs
1Password CLI through Nix if the managed `op` is missing. Apply installs the
shared CLI tools before running build scripts. On macOS, Nix also installs
Firefox, Blueutil, Borders, and SwitchAudioSource. The installer syncs Nix apps
to `~/Applications/Nix Apps` for Spotlight. Homebrew manages the remaining
desktop apps, fonts, and the Syncthing login service. Existing Homebrew tools
stay installed and the Nix profile takes priority in new shells.

## Use

```sh
chezmoi diff
chezmoi apply
chezmoi status
```

Scripts are hidden from `diff` and `status`; use `--exclude=none` to include
them. `make apply` regenerates the machine-local config from
`.chezmoi.toml.tmpl` before applying the dotfiles. Plain `chezmoi apply` keeps
the current config.

Edit files in this repo, then apply. Changes made by an app need to be copied
back into the repo before they can be shared across Macs.

| Config         | Source                                        |
| -------------- | --------------------------------------------- |
| Shell          | `dot_config/zsh`                              |
| Neovim         | `dot_config/exact_nvim`                       |
| tmux           | `dot_config/exact_tmux/tmux.conf`             |
| Kitty          | `dot_config/exact_kitty/kitty.conf`           |
| AeroSpace      | `dot_config/exact_aerospace/aerospace.toml`   |
| Shortcut guide | `dot_hammerspoon/keyguide.lua`                |
| k9s            | `dot_config/private_k9s`                      |
| Vorssaint      | `dot_config/vorssaint/private_settings.plist` |
| Obsidian sync  | `.chezmoidata/obsidian.yaml`                  |

## Obsidian

On macOS, `chezmoi apply` installs Syncthing through the Homebrew package list
and enables its login service with a small after-script. Chezmoi manages
`~/Sync/Obsidian/Notes/.stignore` and the `~/Obsidian` symlink, creating the
vault directories as needed. An existing real directory or file at `~/Obsidian`
is preserved. Vault contents remain unmanaged.

`.chezmoidata/obsidian.yaml` supplies the ignore rules and records the Mac
client settings. Use Syncthing's native UI at `http://127.0.0.1:8384` or its
built-in `syncthing cli` to apply the recorded peer, folder, and network
settings. Pairing requires approving this Mac's own device ID on the server;
installation does not enroll it automatically. The client uses an explicit
server address with discovery, relays, and NAT traversal disabled. Keep NetBird
connected away from home.

Open `~/Sync/Obsidian/Notes` as an existing folder vault after Syncthing reports
Up to Date. Keep Obsidian Sync disabled. In Obsidian's core plugin settings, use
`Daily` for daily notes, `YYYY-MM-DD` for their names, and `Templates/Daily.md`
as their template; set the Templates folder to `Templates`. Share `.obsidian`
settings, bookmarks, themes and plugins through Syncthing. The ignore rules
exclude only `.obsidian/workspace*`, `.obsidian/cache`, `.obsidian/.cache` and
`.DS_Store`, so window layouts and caches stay local. Apply the same rules on
every peer: `.stignore` itself does not sync. Close Obsidian while first syncing
settings, then reopen it after Syncthing reports Up to Date. Back up existing
device settings before enabling this on an established vault; resolve any
settings conflicts using the intended configuration. Use mobile-compatible
community plugins when sharing settings with an iPhone.

Vault contents, Obsidian's vault registration, and Syncthing's keys, API tokens,
and database remain outside this repository. This setup only configures the Mac
and does not read another checkout or change the server.

## Keyboard

| Shortcut                    | Action                             |
| --------------------------- | ---------------------------------- |
| `Command + Space`           | Vorssaint search                   |
| `Option + Space`, then `g`  | Search the complete shortcut guide |
| `Control + Space`, then `g` | tmux shortcut guide                |
| `Control + h/j/k/l`         | Neovim splits and tmux panes       |

AeroSpace uses `Option + Space` as a prefix: `h/j/k/l` focuses windows,
`y/u/i/o` moves them, `p/n` cycles workspaces, and `m` focuses the next monitor.
tmux uses `Control + Space`, with `Control + b` as a fallback. Other Option
bindings remain available to Neovim. The Voyager firmware is managed in
[keyboards/voyager](keyboards/voyager/README.md). Run `make voyager-build` to
build it, or `make voyager-flash` to build and flash it using Zapp. Nix pins the
firmware and build tools; flashing is separate from `chezmoi apply`. On Voyager,
hold `F` (Option) and tap the Space thumb key for AeroSpace, or hold the left
thumb `Tab` (Control) and tap Space for tmux. Release both keys before the
command key. Single taps type `F` / `Tab`; double taps type them twice.

Vorssaint utilities use `Control + Option + Command` plus a key; see the guide.
AeroSpace handles window management and macOS handles app switching. The
keyboard setup script disables the macOS shortcuts that compete with the two
Space prefixes.

After applying:

```sh
aerospace reload-config
tmux source-file ~/.config/tmux/tmux.conf
```

## Vorssaint

When the plist changes, chezmoi backs up your settings to
`~/.local/state/vorssaint/previous-settings.plist`, imports the file and
restarts Vorssaint. This needs a version with `--import-settings` support.
Permissions and Login Items approval stay local.

Vorssaint reads the plist on every launch. Strip the donation prompt version
from new exports so it can't undo a dismissal on another Mac.

```sh
settings=~/dotfiles/dot_config/vorssaint/private_settings.plist
/Applications/Vorssaint.app/Contents/MacOS/Vorssaint --export-settings "$settings"
plutil -remove settings.supportUpdateIntroVersion "$settings"
git -C ~/dotfiles diff -- "$settings"
chezmoi apply
```

Review exports for private snippets or launcher entries before committing them.
Clipboard history stays local, keeps up to 100 items for seven days, and
excludes password managers. Auto-quit excludes development apps and browsers.
Cleanup is scheduled for Monday at 09:00 local time and moves selected items to
Trash.

- [ ] Drop the import script once all Macs run Vorssaint 3.4.4 or later.

## k9s

Uses Catppuccin Mocha. The theme is downloaded through `.chezmoiexternal.toml`.

| Shortcut  | Action                                   |
| --------- | ---------------------------------------- |
| `Shift-1` | Pods                                     |
| `Shift-2` | Deployments                              |
| `Shift-3` | Services                                 |
| `Shift-4` | Events                                   |
| `Shift-5` | Rollout status for the selected workload |
| `Shift-6` | Watch events for the selected resource   |

The plugins use the active context and selected namespace. Press `Control + c`
to return from the events stream; quit k9s with `:q`.

## Neovim

LazyVim lock/state files (`lazy-lock.json`, `lazyvim.json`) are managed directly
by chezmoi, not symlinked: `:Lazy sync` writes through a rename, which breaks a
symlink, so after syncing run
`chezmoi re-add ~/.config/nvim/lazy-lock.json ~/.config/nvim/lazyvim.json` to
bring the update back into the repo before the next `make apply`. `Space g d`
toggles Diffview; `q` closes it without saving or discarding edits.

Project environments come from approved direnv `.envrc` files. Run
`direnv allow` after reviewing a project's configuration. Restart language
servers when their environment changes. Virtualenv selection remains explicit.

Neovim runs `terraform fmt` and `terraform validate` by default. To use
OpenTofu, add the first line below to the project's `.envrc`. Include the rest
if mise pins both tools.

```bash
export NVIM_TERRAFORM_CLI=tofu

watch_file mise.toml
while IFS= read -r bin; do
  PATH_add "$bin"
done < <(mise bin-paths opentofu terraform)
```

For projects with a committed lockfile, run
`tofu init -backend=false -lockfile=readonly` in each root module to install
providers for validation. Repeat when provider versions change.

The local Django ORM plugin has its own
[usage notes](dot_config/exact_nvim/lua/django-orm-analyzer/README.md).

## SSH

Enable the 1Password SSH agent on each Mac. Agent accounts, keys, and
`~/.config/1Password/ssh/agent.toml` stay local. Optional SSH overrides go in
`~/.ssh/config.local`.

AWS configuration is rendered from an explicit 1Password account. See
[tools and secrets](docs/tools-and-secrets.md) for account setup, vault
references, Nix updates and rollback, and NVM management.

## Checks

Start with GNU Make and [mise](https://mise.jdx.dev/). The Nix profile includes
both. Mise installs the CLI tools in [mise.toml](mise.toml), including Python,
Node.js, npm and Corepack. Corepack uses the pnpm version in `package.json`.

```sh
make install
make check
```

Focused checks: `make test-neovim`, `make test-python`, `make test-vorssaint`,
`make test-nix`, `make test-onepassword`, and `make test-secrets`. Neovim checks
require the installed plugins and Python Tree-sitter parser.

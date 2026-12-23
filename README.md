# Dotfiles

This repository uses [chezmoi](https://www.chezmoi.io/) for persistent configuration on my own Macs and Linux machines.

Chezmoi reads the `home/` directory (selected by `.chezmoiroot`). Its `dot_` files become dotfiles, `executable_` installs scripts as executables, and `.chezmoiignore` selects OS- and role-specific files. On initialization, chezmoi asks whether this owned machine is a `workstation` or `server` and saves the answer in its local config. Package lists are rendered into `~/.config/dotfiles/packages/`; installing packages remains a separate step. Older symlink sources remain for migration.

## Fresh personal Mac

1. Set up SSH access to GitHub, then [install chezmoi](https://www.chezmoi.io/install/) (Homebrew's `brew install chezmoi` is also fine if Homebrew is already installed).
2. Clone the repo into chezmoi's default source directory. Choose `workstation` when prompted, then inspect what will be installed:

   ```sh
   chezmoi init git@github.com:Thomasvdam/dotfiles.git
   chezmoi diff
   chezmoi apply --interactive
   ```

3. Create `~/.gitconfig.local` with your identity, signing key, and credential helper. See [the example](examples/gitconfig.local). Keep this file private and out of Git. The shared Mac config enables commit signing, so configure your signing key before committing.
4. Optionally install [Homebrew](https://brew.sh/) and the curated Mac packages. Review the list before running it:

   ```sh
   cat ~/.config/dotfiles/packages/Brewfile
   brew bundle check --file ~/.config/dotfiles/packages/Brewfile
   brew bundle --no-upgrade --file ~/.config/dotfiles/packages/Brewfile
   ```

5. Optionally run `macos/set-defaults.sh` from the repository root (the parent of `chezmoi source-path`) after reviewing its system changes. Install your preferred font separately if Ghostty cannot find `JetBrainsMono NF`.

Mac workstations default to development. For a management Mac, set `management = true` under `[data]` in `~/.config/chezmoi/chezmoi.toml` alongside `role = "workstation"`. Review `chezmoi diff` and apply the changes. This keeps Neovim, tree-sitter-cli and the GUI apps, omits Go, Biome and Graphviz from the Brewfile, and skips Volta, Go, Bun, Blood, Cargo and Google Cloud SDK startup in the managed shells. Open a fresh login session to avoid inherited paths. Installed tools are left in place.

The workstation list includes GUI casks; a Mac with the `server` role gets only the common command-line packages and no Ghostty or Hammerspoon config. For apps with their own updater, the casks are a convenient first install and the app owns subsequent updates. `--no-upgrade` prevents `brew bundle` from upgrading already installed packages. Starship, Bun, Blood, Codex, and Claude Code use the publisher installers described below. Zoxide and Delta stay in Homebrew on macOS. Open a new shell after applying. Package installation and macOS defaults are never automatic during `chezmoi apply` or `chezmoi update`.

After installing LuLu, open it from Applications and follow its prompts to approve the System Extension and Network Filter in macOS System Settings. The cask places the app in Applications, but macOS requires these approvals before its firewall can run.

Zsh loads `zsh-autosuggestions` when the Homebrew package is installed. It offers a dimmed match from command history as you type; press Right Arrow at the end of the line to accept it. Install it with the Mac package list above, or run `brew install zsh-autosuggestions` on an existing machine.

<a id="optional-owner-scoped-github-cli-on-the-mac-mini"></a>

### Optional owner-scoped GitHub access on the Mac mini

The owner-scoped `gh` wrapper and HTTPS Git credential helper are disabled by default. Enable them only in the Mac mini's `personal` account; do not enable it for `desky`, the admin account, or a generic `workstation` role. In that account, add this data value to `~/.config/chezmoi/chezmoi.toml` under the existing `[data]` table:

```toml
gh_token_wrapper = true
```

Then review and apply the opt-in change, and start a new shell so the wrapper wins over Homebrew's `gh`:

```sh
chezmoi diff
chezmoi apply
type -a gh
```

Create one generic-password item in your login Keychain for each GitHub user or organization you want to use. Set the account to your macOS username, set the service to `github-token-<owner>` using the lowercase GitHub owner, and paste the corresponding fine-grained PAT in the password field.

| GitHub owner | Keychain service |
| --- | --- |
| `MyUsername` | `github-token-myusername` |
| `Example-Org` | `github-token-example-org` |

Add a Keychain item to enable a new owner. To remove an owner, delete its item and revoke the PAT on GitHub if you no longer need it. Rename any entries created from the earlier example to use lowercase owner names. Limit each token to the selected repositories and permissions it needs. Keep tokens out of the repo and chezmoi configuration.

The wrapper selects the owner from `--repo`/`-R`, then `GH_REPO`, then the checkout's `origin`. Explicit targets use `OWNER/REPO` or `github.com/OWNER/REPO`. The origin can be an HTTPS or SSH GitHub remote. The wrapper supplies the token to `/opt/homebrew/bin/gh` through `GH_TOKEN` for that invocation. Missing Keychain entries, non-GitHub hosts, and conflicting targets fail without using a saved login. Use `/opt/homebrew/bin/gh` directly for `gh auth` commands. HTTPS Git operations on `github.com` use the same Keychain items through the owner-scoped Git credential helper. Use remotes in the form `https://github.com/OWNER/REPO.git`. The helper gets the owner from the remote path and stops when the matching item is missing or unreadable. Other hosts retain the usual credential helper.

Changing `gh_token_wrapper` back to `false` restores the usual Git credential configuration and makes chezmoi empty the wrapper activation marker. A new shell then uses the usual `gh` on `PATH`.

The wrapper is intended for repository-scoped commands such as `gh issue`, `gh pr`, and `gh api`. It requires an owner from `--repo`/`-R`, `GH_REPO`, or the current checkout's `origin`, so commands without a repository context (for example `gh auth`, which is disabled, or account-wide commands) fail closed. It does not inspect arbitrary URL arguments.

## Fresh owned Linux server

1. Install chezmoi using its [binary installer](https://www.chezmoi.io/install/) or your distribution's package manager. Choose `server` when prompted, then inspect as above:

   ```sh
   chezmoi init git@github.com:Thomasvdam/dotfiles.git
   chezmoi diff
   chezmoi apply --interactive
   ```

2. Create `~/.gitconfig.local` with at least your name and email. Enable signing there only if that machine has a usable key. Linux does not receive the Mac-only Hammerspoon or Ghostty configuration.
3. For an owned Debian/Ubuntu machine, optionally review and install the modest CLI list:

   ```sh
   cat ~/.config/dotfiles/packages/apt.txt
   repo=$(dirname "$(chezmoi source-path)")
   "$repo/packages/linux/install-apt.sh"
   ```

   Other distributions need their own package list. A Linux `workstation` adds Neovim and the C build tools to this list; `server` keeps the smaller base. Shell startup checks for optional programs, so installing this list is not required for a usable shell.

The managed `~/.bashrc` loads the shared aliases and functions. Zsh is also supported if you choose it as your interactive shell. On Ubuntu, install the listed `fd-find` package and the shell aliases `fd` to its `fdfind` executable. This setup does not change your login shell or provision the VPS.

## LazyVim on development machines

Choose the `workstation` role on a development Mac or Linux machine. Chezmoi manages `~/.config/nvim/init.lua`, and the workstation package list includes Neovim. Choose `server` on the Time Machine Raspberry Pi to skip both.

After the package step, launch `nvim` with network access. The first launch downloads lazy.nvim, LazyVim, and its default plugins. Run `:LazyHealth` to check the setup.

LazyVim requires Neovim 0.11.2 or newer with LuaJIT, and its syntax parsers use the Tree-sitter CLI and a C compiler. Both development and management Mac Brewfiles include the CLI. On Debian/Ubuntu, check `nvim --version` after the apt step. If your release ships an older version, install a compatible [upstream Neovim build](https://github.com/neovim/neovim/releases). Install the [Tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md) if `tree-sitter --version` is unavailable.

## Tools installed outside package managers

On an owned Mac or Linux machine, install selected tools explicitly from the repository root (the parent of `chezmoi source-path`):

```sh
./tools/install.sh rustup starship bun codex claude
# On Ubuntu, also install zoxide and git-delta:
./tools/install.sh zoxide git-delta
```

Run the second command only on Ubuntu. On other Linux distributions, run `./tools/install.sh zoxide` alone. The script checks the OS before installing anything and skips tools already on `PATH`, including Homebrew installations. Review the publishers' install instructions for [Rustup](https://rustup.rs/), [Starship](https://starship.rs/), [Bun](https://bun.sh/docs/installation), [Codex](https://learn.chatgpt.com/docs/codex/cli), [Claude Code](https://code.claude.com/docs/en/setup), and [Zoxide](https://github.com/ajeetdsouza/zoxide#installation) before running it. These tools install as your user. Ubuntu Delta is downloaded from the [latest release](https://github.com/dandavison/delta/releases) for the machine's Debian architecture and installed with `sudo apt-get install`; apt asks before making system changes. Linux needs `unzip` for Bun. Outside management mode, the managed shells load `~/.cargo/bin`, `~/.local/bin`, and `~/.bun/bin`. Open a new shell after installation. The managed `~/.bunfig.toml` sets a seven-day minimum release age for Bun packages.

On a development workstation, install [Blood](https://blood-lang.org/) separately for each account that needs it. Run `./tools/install.sh blood` from the repository root without sudo. Open a new Zsh or Bash session and run `blood --version`. Both shells add `~/.blood/bin` when it exists on workstations, except on management Macs.

For updates, keep using the original install channel: `rustup update` for Rust, `bun upgrade` for Bun, `claude update` for Claude Code, and the publisher installer again for Codex, Starship, and Zoxide. Delta can be updated by reinstalling its current Ubuntu `.deb`. If a tool was installed with Homebrew, update it with Homebrew instead. These tool installs and updates never run during `chezmoi apply` or `chezmoi update`.

## Keeping owned machines in sync

Change managed files in chezmoi's source directory (`chezmoi cd`), commit, and push through Git. On another owned machine, use the one-step update:

```sh
chezmoi update
```

`chezmoi update` pulls the repository and applies its managed files. To inspect incoming changes first, run `chezmoi git -- pull --ff-only`, then `chezmoi diff` and `chezmoi apply --interactive`. Neither workflow installs or upgrades packages. If you edit a managed file directly in your home directory, use `chezmoi add FILE` to bring that change into the source, or `chezmoi edit FILE` to edit the source directly.

## Machine-specific settings

- `~/.gitconfig.local` holds Git identity, signing key, and credential helper. The shared `.gitconfig` includes it. To use Delta after installing it, enable the optional pager and interactive diff settings in [the example](examples/gitconfig.local). On machines previously using the shared Delta settings, add those lines locally to keep using Delta.
- `~/.config/dotfiles/local.sh` is an optional, untracked shell hook sourced on owned machines. Keep it compatible with Bash and Zsh. The older `~/.zshlocals` hook still works in Zsh during migration.
- The local `role` is `workstation` or `server`; the OS comes from chezmoi. Mac workstation-only files are selected by `.chezmoiignore`. For machine-specific nonsecret files that should travel through Git, add a narrowly scoped chezmoi template or ignore rule rather than hardcoding a home path into shared config. The role is stored locally in `~/.config/chezmoi/chezmoi.toml` under `[data]`. Edit that value, review `chezmoi diff`, then run `chezmoi apply` to change roles. Chezmoi does not delete files that become ignored; remove old Mac GUI config manually if you switch an existing workstation to `server`.

The shared shell files live in `home/dot_config/dotfiles/shell`. `home/dot_zshrc.tmpl` and `home/dot_bashrc.tmpl` load them on owned machines.

TODO:
- Check other existing dotfiles/config files

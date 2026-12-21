# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Operating principle

When asked to install, configure, or change something on this machine, always prefer expressing it declaratively in this Nix config (`modules/`, `home/`) over doing it manually or out-of-band. Only fall back to a manual/imperative step when it genuinely can't be done through the Nix config (e.g. one-time interactive setup, GUI-only license activation, secrets) — and in that case, tell me explicitly that it's not possible from the config and what I need to do by hand instead. Don't silently do something outside the config.

## What this is

A multi-host flake. `hosts.nix` is the machine registry (names = second-brain `machine_id`s):

- `mac-personal` - `nix-darwin` + `home-manager` on `Ruchis-MacBook-Air` (`aarch64-darwin`, user `ruchirajkarki`). System-level state (Homebrew, macOS defaults, users) lives in `modules/`.
- `work-pc-wsl`, `gorkha-vps`, `racknerd-ktm` - **standalone home-manager** on existing Ubuntu (`x86_64-linux`). Only the user environment is Nix-managed; the OS (apt packages, Docker, UFW, Tailscale, sshd, Azure CLI, wslu) is not, and should not be moved into this repo without asking.

User-level dotfiles/tooling live in `home/` and are shared by every host. On the Linux hosts, root-level pieces home-manager can't do (currently only the `tailscaled` systemd service) live in `system/` and are applied with numtide **system-manager** (`systemConfigs.<hostname>`, `make system`); everything else system-level stays with Ubuntu.

## Commands

The Makefile branches on `uname`: nix-darwin on macOS, home-manager target `<user>@<hostname>` on Linux (override with `HM_TARGET=`).

- `make deploy` - build and switch (macOS needs `sudo`). The standard way to apply changes. Alias `nd`.
- `make build` - build only; use it to verify a change evaluates/builds before applying.
- `make dry-run` - build, then preview what a switch would change.
- `make check` - `nix flake check` (only checks the current platform; darwin can't be checked from Linux, but `nix eval --raw .#darwinConfigurations.Ruchis-MacBook-Air.system.drvPath` evaluates it).
- `make fmt` - format all `.nix` files with Alejandra. Run before committing.
- `make gc` - prune generations older than 14 days and GC/optimise the store now.
- `make hosts` - list hosts.
- `make system` / `make system-build` (Linux) - apply/build `system/` via system-manager (`switch --sudo`: evaluates as the user, activates as root). `--target-host` on the system-manager CLI can deploy to a VPS over SSH.

New files must be `git add`ed (or `git add -N`) before Nix can see them. There is no test suite; correctness is verified by building every affected host. When touching shared `home/` modules, build all Linux hosts (`nix build '.#homeConfigurations."<user>@<host>".activationPackage'`) and evaluate the darwin drvPath.

## Architecture

Nix is installed and managed by **Determinate Nix** on every host, so on macOS `nix.enable = false`. That makes `nix.settings`, `nix.gc` and `nix.optimise` unusable: daemon settings belong in `/etc/nix/nix.custom.conf`, and GC is a custom launchd daemon (`org.nixos.nix-gc`, weekly) in `modules/nix-core.nix`. Linux hosts have no scheduled GC; run `make gc`.

Entry point is `flake.nix`: it imports `hosts.nix`, adds `machineId` (the attribute name) to each entry, and passes `host` (the whole entry) plus `username`, `useremail`, `hostname` and every flake input to all modules via `specialArgs` / `extraSpecialArgs`. Machine identity therefore lives only in `hosts.nix`.

- `darwinConfigurations.<hostname>` (kind `darwin`): `modules/*` + nix-homebrew + home-manager with `home/` and `home/colima.nix`.
  - `nix-core.nix` - nixpkgs settings, weekly Nix GC daemon, Homebrew cache-cleanup agent.
  - `system.nix` - macOS defaults. Prefer typed `system.defaults.*` options; use `CustomUserPreferences` only for keys nix-darwin has no option for.
  - `packages.nix` - `environment.systemPackages` (shared lists from `lib/cli-packages.nix` + macOS-only tools) and `fonts.packages`.
  - `homebrew.nix` - `nix-homebrew` and the `homebrew` block. `onActivation.cleanup = "zap"` means anything removed from this list is uninstalled, app data included, on the next deploy.
  - `host-users.nix` - hostname/computerName and the macOS user account.
- `homeConfigurations."<user>@<hostname>"` (kind `home`): `home/` + `home/linux.nix` (+ `home/wsl.nix` when `host.wsl`). `packages.<linux>.home-manager` exposes the pinned home-manager CLI for bootstrap.

Per-host differences are gated on `host` fields, never on duplicated modules: `host.kind` (`darwin`/`home`), `host.profile` (`workstation` installs npm agent CLIs and Neovim's JS tooling; `server` stays lean, though every host gets LazyVim's compiler/tree-sitter/ripgrep deps), `host.wsl` (`home/wsl.nix`: Google Chrome + `CHROME_PATH`, wslview, Windows Git Credential Manager; GUI/browser packages never go on the `server` hosts). `home/second-brain.nix` exports `OBSIDIAN_VAULT_PATH`, `SECOND_BRAIN_MACHINE`, `DISABLE_TELEMETRY` from `host`, because home-manager owns the zsh startup files and the vault's `setup_vault_env.py` can't write to them.

`home/nvm.nix` sources nvm from the `nvm-src` flake input (nvm isn't in nixpkgs; bump the tag in `flake.nix` to upgrade) with `NVM_DIR=~/.nvm` for installed versions. It loads with `--no-use`, so the Nix `nodejs_22` stays the default `node`; a `chpwd` hook runs `nvm use` in directories with an `.nvmrc` and `nvm deactivate` when leaving.

Tailscale: macOS uses the `tailscale-app` cask; Linux runs `tailscaled` from `system/tailscale.nix` (state `/var/lib/tailscale`, same as the apt package, so migrating keeps node identity) with the CLI also in `home/linux.nix`. T3 Code: `home/t3.nix` installs the `t3` CLI from npm on every host (nixpkgs `t3code` lags); macOS also gets the `t3-code@nightly` desktop cask. Claude Code (`home/claude.nix`) and Freebuff (`home/freebuff.nix`) are likewise npm-installed on every host, servers included.

Where things go: a tool with a home-manager `programs.*` module is configured in `home/` (don't also list it as a package); plain CLI packages go in `lib/cli-packages.nix` (shared) or `modules/packages.nix` (macOS-only); GUI apps and anything missing from nixpkgs go in `modules/homebrew.nix`.

`home/git.nix` takes the git identity from `host.gitName`/`host.gitEmail` and pulls in `gitalias` (170+ short git aliases); `home/gh.nix` pulls in `awesome-gh-aliases`. Both are documented in full in `README.md`. Activation deletes `~/.gitconfig`, so machine-specific git settings (e.g. the WSL credential helper) must be declared in Nix, not with `git config --global`.

`scripts/install-rosetta.sh` / `uninstall-rosetta.sh` are wrapped into packages via `writeShellScriptBin` in `packages.nix` and exposed as the `install-rosetta` / `uninstall-rosetta` commands on macOS.

## Conventions

- Format Nix files with `nix fmt` (Alejandra); 2-space indentation, trailing commas, sorted attributes where practical.
- Name modules kebab-case (e.g. `homebrew-mirror.nix`).
- Keep system-wide concerns in `modules/`, user-specific/dotfile concerns in `home/` — don't cross-contaminate.
- Work directly on `main` (owner rule, 2026-12-04): commit and push to `main`, no feature branches or PRs for this repo.
- Commit messages follow Conventional Commits (`feat(home): ...`, `fix(modules): ...`).
- Before committing: run `nix build` for the host and `nix flake check`. When touching `home/git.nix` specifically, be aware activation overwrites `~/.gitconfig`.
- Never commit secrets; verify the host entry in `hosts.nix` is correct before deploying.

## Project Agents & Special Implementations

### DeepSeek Integration
- **Implementation**: Created a `claude-deep` wrapper function in `home/shell.nix`.
- **Purpose**: Allows using the Claude CLI with DeepSeek's Anthropic-compatible API.
- **Mechanism**: Overrides `ANTHROPIC_BASE_URL` to `https://api.deepseek.com/anthropic` and reads the API key from `~/.config/deepseek.env`.
- **Model Mapping**: Default models (Sonnet/Opus/Haiku) are mapped to `deepseek-flash`.
- **Switching**: Use `claude-deep-flash` or `claude-deep-pro` aliases.

### Tavily Integration
- **Purpose**: Web search and research capabilities for the agent.
- **CLI**: Installed via `pipx install tavily-cli`.
- **Skills**: Installed via `npx skills add tavily-ai/skills`.
- **Auth**: Managed via `tvly login`.

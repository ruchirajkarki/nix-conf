# nix-conf

Declarative config for all of Ruchi's machines, one flake:

| Host (`hosts.nix`) | Machine | How |
| --- | --- | --- |
| `mac-personal` | `Ruchis-MacBook-Air`, aarch64-darwin | nix-darwin (system) + home-manager + nix-homebrew |
| `work-pc-wsl` | WSL2 Ubuntu on `DESKTOP-B2GRB3G` | standalone home-manager, `workstation` profile |
| `gorkha-vps` | `gorkha` (root) | standalone home-manager, `server` profile |
| `racknerd-ktm` | `ktm` (user `subash`) | standalone home-manager, `server` profile |

Linux hosts also get a small Nix-managed system layer (`system/`, applied
with [system-manager](https://github.com/numtide/system-manager)) for things
home-manager can't do as a user: currently the Tailscale daemon.

Nix itself is installed by [Determinate Nix](https://github.com/DeterminateSystems/nix-installer)
everywhere. On Linux only the user environment is managed by Nix; the OS
(apt, Docker, UFW, Tailscale, sshd, Azure CLI, wslu) stays with Ubuntu. Host
names match `machine_id` in the second-brain vault's `docs/agents/machines.md`.

## Usage

The same commands work on every host; the Makefile picks nix-darwin on macOS and
home-manager (`<user>@<hostname>`) on Linux.

| Command        | What it does                                                 |
| -------------- | ------------------------------------------------------------ |
| `make deploy`  | build and switch (alias: `nd`)                               |
| `make build`   | build only, to check a change evaluates                      |
| `make dry-run` | build, then show what a switch would change                  |
| `make check`   | `nix flake check`                                            |
| `make fmt`     | format with Alejandra                                        |
| `make update`  | bump flake inputs                                            |
| `make gc`      | prune generations older than 14 days, GC and optimise now    |
| `make hosts`   | list configured hosts                                        |
| `make system`  | Linux only: apply `system/` (tailscaled) via system-manager  |
| `make system-build` | Linux only: build `system/` without applying            |

On macOS, garbage collection also runs on its own every Sunday at 03:00
(launchd job `org.nixos.nix-gc`, log at `/var/log/nix-gc.log`), followed by a
Homebrew cache prune at 03:30. On Linux run `make gc` by hand.

### New Linux host

1. Install Determinate Nix: `curl -fsSL https://install.determinate.systems/nix | sh -s -- install`
2. `git clone git@github.com:ruchirajkarki/nix-conf.git ~/nix-conf && cd ~/nix-conf`
3. Add an entry to `hosts.nix` (`kind = "home"`, hostname = `hostname` output).
4. First switch (no `make` yet): `nix run .#home-manager -- switch -b hm-backup --flake .`
   After that, `make deploy` / `nd`.
5. Tailscale: if the host already has Tailscale from apt, stop it first
   (`sudo systemctl disable --now tailscaled`; state in `/var/lib/tailscale`
   is reused). Then `make system`, `sudo apt remove tailscale` if it was there,
   and `sudo tailscale up` (plus your flags, e.g. `--ssh`) on a fresh host.
   Do this from the public IP, not over Tailscale SSH.
6. Make the Nix zsh the login shell (the distro zsh doesn't match fzf-tab's
   compiled module and prompts "fzftab module needs to be rebuild" on every
   shell):
   `echo ~/.nix-profile/bin/zsh | sudo tee -a /etc/shells && sudo usermod -s ~/.nix-profile/bin/zsh $USER`

Pre-existing dotfiles that home-manager would overwrite are renamed with a
`.hm-backup` suffix. zsh config moves to `~/.config/zsh` (`ZDOTDIR`), so an old
`~/.zshrc` (e.g. oh-my-zsh) is no longer read; delete `~/.zshenv` to go back.

## Layout

```
flake.nix            entry point; builds darwin + home-manager configs from hosts.nix
hosts.nix            machine registry: hostname, user, git identity, profile, vault path
lib/cli-packages.nix shared CLI package lists (base / gnu / workstation / server)
modules/             system level (nix-darwin, macOS only)
  nix-core.nix       nixpkgs settings, scheduled GC
  system.nix         macOS defaults: Dock, Finder, keyboard, trackpad, ...
  packages.nix       system CLI tools and fonts from nixpkgs
  homebrew.nix       Homebrew brews and casks (cleanup = "zap")
  host-users.nix     hostname and user account
home/                user level (home-manager, every host)
  default.nix        imports the shared modules below
  shell.nix          zsh, aliases, claude-* wrappers
  core.nix           direnv, nix-index, zoxide, eza, yazi, tmux
  fzf-bat.nix        fzf and bat
  git.nix, gh.nix    git (curated aliases, delta) and GitHub CLI (awesome-gh-aliases)
  glearn.nix         interactive Git shortcut trainer (`glearn` / `git learn`)
  starship.nix       prompt
  node.nix           Node, pnpm/corepack, npm-installed CLIs (workstations)
  nvm.nix            nvm (pinned flake input), auto-switch on .nvmrc
  neovim.nix         Neovim; its kickstart-based config lives in home/nvim/
  ntl-acp.nix        T3 Code ACP launcher (adapter lives in the vault)
  second-brain.nix   OBSIDIAN_VAULT_PATH / SECOND_BRAIN_MACHINE per host
  colima.nix         macOS only: Docker VM via launchd
  t3.nix             T3 Code CLI/server (`t3`, npm) on every host
  linux.nix          Linux only: CLI packages, genericLinux integration
  wsl.nix            WSL only: Google Chrome, wslview browser, Windows Git Credential Manager
system/              Linux system level (system-manager)
  tailscale.nix      tailscaled systemd service + CLI
scripts/             install-rosetta / uninstall-rosetta
tools/glearn/        Go + Bubble Tea interactive Git alias & workflow trainer
```

Rule of thumb: a tool with a home-manager `programs.*` module is configured in
`home/`; plain CLI packages go in `lib/cli-packages.nix` (shared) or
`modules/packages.nix` (macOS-only); GUI apps and anything missing from nixpkgs
go in `modules/homebrew.nix`. Gate per-host differences on the `host` argument
(`host.kind`, `host.profile`, `host.wsl`) rather than adding per-host copies.

## Git Workflow, Aliases & `glearn`

Git is configured declaratively across every host in `home/git.nix`, `home/shell.nix`, `lib/cli-packages.nix` (`git-extras`), and `home/glearn.nix`.

### Interactive Trainer (`glearn` / `git learn`)

Run `glearn` (or `git learn`) on any host to browse, search, drill, and practice every Git alias, Zsh shortcut, `git-extras` command, and Git setting directly generated from your Nix config:

- `glearn` — Bubble Tea TUI with live search, category browser, SM-2 spaced-repetition drills, `/tmp` sandbox labs, and mastery dashboard
- `glearn drill [--mode due|weak|all]` — spaced-repetition recall & multiple-choice quizzes
- `glearn lab [id | --list]` — disposable `/tmp` Git sandbox challenges (`wip-save`, `unwip-restore`, `uncommit-soft`, `amend-no-edit`, `fixup-target`, `gone-cleanup`, `worktree-new`, `rom-rebase`, `ignore-pattern`, `zdiff3-rerere`)
- `glearn list [--layer git-alias|zsh|git-extras|git-config]` / `glearn search <query>` — quick CLI cheatsheet
- `glearn stats` / `glearn sync` — view progress (`~/.local/state/glearn/progress.json`) and merge across machines via `$OBSIDIAN_VAULT_PATH/.glearn-progress.json`

### Modern Git Settings (`home/git.nix`)

- `init.defaultBranch = "main"`, `push.autoSetupRemote = true`, `push.default = "current"`
- `pull.rebase = true`, `fetch.prune = true`, `fetch.pruneTags = true`
- `rebase.autoStash = true`, `rebase.autoSquash = true`, `rebase.updateRefs = true`
- `rerere.enabled = true`, `rerere.autoupdate = true`
- `branch.sort = "-committerdate"`, `tag.sort = "version:refname"`
- `diff.algorithm = "histogram"`, `diff.colorMoved = "default"`, `merge.conflictStyle = "zdiff3"`, `help.autocorrect = "prompt"`, plus `delta`

### Curated Git Aliases (`home/git.nix`)

**1. Status & Diff**
- `st` = `status -sb` | `s` = `status -s`
- `d` / `df` = `diff` | `ds` / `dc` = `diff --staged` / `diff --cached`
- `dt` = `difftool` | `dstat` = `diff --stat`

**2. Branch, Switch & Cleanup**
- `sw` = `switch` | `swc` = `switch -c` | `co` = `checkout` | `cob` = `checkout -b`
- `br` = `branch` | `bra` = `branch -a` | `brd` = `branch -d` | `brdf` = `branch -D`
- `default` = auto-detect repo default branch (`origin/HEAD` -> `main` / `develop` / `development` / `master`)
- `swdef` = switch to auto-detected default branch | `swm` / `swd` / `swdev` / `swdv` / `swt` / `sws` / `swp` = `switch main|dev|develop|development|testing|staging|production`
- `gone` / `gonef` = `fetch --prune` and delete (`-d` / `-D`) local branches whose remote tracking branch is `: gone]`

**3. Stage, Commit, Fixup & Recovery**
- `a` = `add` | `aa` = `add --all` | `ap` = `add --patch`
- `unstage` = `restore --staged --` | `discard` = `restore --`
- `ci` = `commit` | `cm` = `commit --message` | `cam` = `commit --all --message`
- `amend` = `commit --amend --no-edit` | `amendm` = `commit --amend --message`
- `fixup` = `commit --fixup` | `uncommit` = `reset --soft HEAD~1`
- `pick` / `pickc` / `picka` = `cherry-pick` / `--continue` / `--abort`

**4. Logs, History & Search**
- `lg` = color graph log | `lga` = color graph log (`--all`)
- `l` = `log --oneline -n 20` | `ls` / `ll` = decorated recent log / with `--numstat`
- `last` = `log -1 HEAD --stat` | `who` = `shortlog -sn --no-merges` | `search` = `log -S`

**5. Fetch, Pull, Push, Rebase & Sync**
- `f` = `fetch --all --prune` | `pl` = `pull` | `plr` = `pull --rebase`
- `p` = `push` | `pu` = `push -u origin HEAD`
- `pf` / `pfwl` = `push --force-with-lease --force-if-includes`
- `rb` / `rbi` / `rbc` / `rba` / `rbs` = `rebase` / `-i` / `--continue` / `--abort` / `--skip`
- `rom` = fetch origin and rebase onto `origin/$(git default)`
- `up` = `pull --rebase --prune && push`

**6. Stash, Worktree & Bisect**
- `sh` / `sha` / `shl` / `shp` / `shd` / `shs` = `stash` / `apply` / `list` / `pop` / `drop` / `show -p`
- `wt` / `wta` / `wtl` / `wtr` / `wtp` = `worktree` / `add` / `list` / `remove` / `prune`
- `wtnew <branch>` = create sibling worktree `../<branch>` (existing or new branch)
- `bs` / `bsb` / `bsg` / `bsr` = `bisect` / `bad` / `good` / `reset`

**7. Interactive `fzf` + `delta` Pickers**
- `fsw` = fuzzy branch switch sorted by committer date with log preview
- `flog` = fuzzy commit browser with `delta` diff preview (`Enter` opens in `less`)
- `ffix` = fuzzy-pick a commit to create `commit --fixup`
- `fsh` = fuzzy-pick a stash with `delta` preview and apply

**8. Meta & Submodules**
- `aliases` = list all Git aliases sorted alphabetically | `clean-dry` = `clean -nd`
- `subup` / `update` = `submodule update --init --recursive` | `foreach` = `submodule foreach`

### Zsh Git Shortcuts (`home/shell.nix`)

- `g` = `git` | `gst` = `git st` | `gs` = `git stash`
- `gsw` = `git switch` | `gswc` = `git switch -c`
- `gpl` = `git pull` | `gplr` = `git pull --rebase`
- `gps` = `git push` | `gpf` = `git pf`
- `gcmsg` = `git commit -m` | `gdf` = `git diff` | `glg` = `git lg`

### `git-extras` Highlights (`lib/cli-packages.nix`)

Installed on every machine: `git summary`, `git info`, `git effort`, `git standup`, `git authors`, `git wip`, `git unwip`, `git undo`, `git ignore`, `git root`, `git lock` / `git unlock`, `git delete-merged-branches`, `git release`, `git changelog` (note: `git sync` in `git-extras` resets hard — use `git up` for normal pull-rebase + push).


## GitHub CLI Aliases (awesome-gh-aliases)

This configuration includes [awesome-gh-aliases](https://github.com/yashbhutwala/awesome-gh-aliases) - useful aliases and API scripts for the GitHub CLI (`gh`).

### Complete GitHub CLI Aliases Reference

**PR Operations**
- `gh pv` = pr view

**Issue Operations**
- `gh bugs` = issue list --label="bugs"
- `gh epicsBy <AUTHOR>` = issue list --author="$1" --label="epic"
- `gh igrep <LABEL> <SEARCH>` = !gh issue list --label="$1" | grep -i $2

**User Information**
- `gh user` = api user (fetch authenticated user info as JSON)

**Advanced GraphQL Queries**

- **`gh list-milestones`** - List open milestones for current repository (with pagination)
  ```bash
  gh list-milestones
  ```
  Output: Tab-separated values of milestone number and title

- **`gh pr-files-changed <PR_NUM>`** - List files changed in a pull request (with pagination)
  ```bash
  gh pr-files-changed 42
  ```
  Output: Tab-separated values of file paths

- **`gh list-repos <USERNAME>`** - List repositories for a specific user (with pagination)
  ```bash
  gh list-repos octocat
  ```
  Output: Tab-separated values of repository names

- **`gh search-repos <COUNT> <QUERY>`** - Search repositories with star counts (with pagination)
  ```bash
  gh search-repos 10 "language:go stars:>1000"
  ```
  Output: Tab-separated values of repository name and star count

### Usage Examples

```bash
# View current PR
gh pv

# List all issues labeled as bugs
gh bugs

# List issues for a specific author with epic label
gh epicsBy octocat

# Search for issues with a specific label
gh igrep "feature-request" "authentication"

# Get authenticated user info
gh user

# List milestones in current repo
gh list-milestones

# See what changed in PR #42
gh pr-files-changed 42

# List all repositories for a user
gh list-repos octocat

# Search for Go repositories with over 1000 stars
gh search-repos 10 "language:go stars:>1000"
```

For implementation details, check [home/gh.nix](home/gh.nix).

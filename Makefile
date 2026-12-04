NIX   := nix --extra-experimental-features 'nix-command flakes'
UNAME := $(shell uname -s)

.PHONY: deploy build check dry-run fmt update gc hosts system system-build

ifeq ($(UNAME),Darwin)
# ---------------------------------------------------------------- macOS ----
HOST  := Ruchis-MacBook-Air
SYSTEM_PROFILE := /nix/var/nix/profiles/system
NIX_ENV := /nix/var/nix/profiles/default/bin/nix-env

# Build as the normal user, then only hand root the already-built ./result to
# activate. Deliberately no `nix` evaluation as root: the repo is owned by
# $(USER), and Nix's git fetcher refuses to open a repo owned by another uid
# ("repository path ... is not owned by current user"), while root also has its
# own Nix caches. `darwin-rebuild switch` would do that evaluation as root.
deploy: build ## build and switch
	sudo -H $(NIX_ENV) -p $(SYSTEM_PROFILE) --set ./result
	sudo ./result/sw/bin/darwin-rebuild activate

build: ## build without switching
	$(NIX) build .#darwinConfigurations.$(HOST).system

dry-run: build ## show what a switch would change
	$(NIX) store diff-closures /run/current-system ./result

gc: ## delete generations older than 14 days, GC and optimise the store now
	sudo nix-collect-garbage --delete-older-than 14d
	nix store optimise

else
# ---------------------------------------------------------------- Linux ----
# Standalone home-manager. Targets are named <user>@<hostname> in flake.nix;
# override with `make deploy HM_TARGET=...` if the hostname ever changes.
HM_TARGET ?= $(shell id -un)@$(shell hostname)
HM_PROFILE := $(HOME)/.local/state/nix/profiles/home-manager

# `-b hm-backup` renames any pre-existing dotfile home-manager would overwrite
# instead of aborting the switch.
deploy: ## build and switch
	$(NIX) run .#home-manager -- switch -b hm-backup --flake '.#$(HM_TARGET)'

build: ## build without switching
	$(NIX) build '.#homeConfigurations."$(HM_TARGET)".activationPackage'

dry-run: build ## show what a switch would change
	$(NIX) store diff-closures $(HM_PROFILE) ./result

# System level (system/: tailscaled, ...) via numtide system-manager. Evaluates
# as $(USER); only activation runs under sudo.
SYS_TARGET ?= $(shell hostname)

system: ## apply system/ (root daemons, /etc) with system-manager
	$(NIX) run .#system-manager -- switch --sudo --flake '.#$(SYS_TARGET)'

system-build: ## build system/ without applying
	$(NIX) build '.#systemConfigs.$(SYS_TARGET)'

gc: ## delete generations older than 14 days, GC and optimise the store now
	$(NIX) run .#home-manager -- expire-generations '-14 days'
	sudo nix-collect-garbage --delete-older-than 14d
	nix store optimise
endif

check: ## evaluate the flake
	$(NIX) flake check

fmt: ## format nix files
	$(NIX) fmt .

update: ## bump flake inputs
	$(NIX) flake update

hosts: ## list configured hosts
	@$(NIX) eval --raw --impure --expr 'builtins.concatStringsSep "\n" (builtins.attrNames (import ./hosts.nix)) + "\n"'

{pkgs, ...}: {
  # system-manager (via userborn) owns /etc/passwd entries for users it
  # declares, so a manual `chsh` is rewritten on the next `make system`.
  # Declare the login shell here instead. Root is intentionally left on the
  # distro default shell; the interactive user on gorkha is `subash`
  # (moved off root 2026-12-05). uid/gid are not pinned: subash is 1001 on
  # gorkha and 1000 on ktm, and userborn keeps an existing user's ids.
  #
  # pkgs.zsh is the same derivation home-manager builds, so the Linux zsh
  # guard in home/linux.nix sees a matching $ZSH_VERSION and does not exec into
  # a second zsh. The NixOS users module asserts programs.zsh.enable when the
  # shell is set to a shell package, which system-manager does not provide, so
  # skip that check; home-manager already owns ZDOTDIR and the zsh config.
  users.users.subash = {
    isNormalUser = true;
    group = "subash";
    home = "/home/subash";
    description = "Subash Karki";
    extraGroups = ["sudo" "users" "docker"];
    shell = pkgs.zsh;
    ignoreShellProgramCheck = true;
  };
  users.groups.subash = {};
}

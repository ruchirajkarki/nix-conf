{pkgs, ...}: {
  # system-manager (via userborn) owns root's /etc/passwd entry on hosts whose
  # only login user is root, e.g. gorkha. A manual `chsh` is rewritten back to
  # system-manager's bash on the next `make system`, so declare the login shell
  # here instead.
  #
  # pkgs.zsh is the same derivation home-manager builds, so the Linux zsh
  # guard in home/linux.nix sees a matching $ZSH_VERSION and does not exec into
  # a second zsh. The NixOS users module asserts programs.zsh.enable when the
  # shell is set to a shell package, which system-manager does not provide, so
  # skip that check; home-manager already owns ZDOTDIR and the zsh config.
  users.users.root = {
    shell = pkgs.zsh;
    ignoreShellProgramCheck = true;
  };
}

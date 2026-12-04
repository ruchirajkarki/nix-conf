{...}: {
  # WSL2 on the work PC. Windows-side tooling stays outside Nix:
  # - Azure CLI is installed from Microsoft's apt repo (/usr/bin/az).
  # - Links open in the Windows browser through `wslview` from the apt `wslu`
  #   package; without it `az login` truncates the OAuth URL at the first `&`.
  # - Git auth for Azure Repos goes through the Windows Git Credential Manager,
  #   so WSL shares the Windows sign-in.
  home.sessionVariables.BROWSER = "wslview";

  programs.git.settings.credential = {
    helper = "/mnt/c/Program\\ Files/Git/mingw64/bin/git-credential-manager.exe";
    "https://dev.azure.com".useHttpPath = true;
  };

  programs.zsh.initContent = ''
    # New WSL terminals start in the Windows home (/mnt/c/...); jump to the
    # Linux home, where the repos live and file IO is fast.
    if [[ "$PWD" == /mnt/c || "$PWD" == /mnt/c/* ]]; then
      cd ~
    fi
  '';
}

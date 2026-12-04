{
  pkgs,
  lib,
  ...
}: {
  # WSL2 on the work PC. Windows-side tooling stays outside Nix:
  # - Azure CLI is installed from Microsoft's apt repo (/usr/bin/az).
  # - Links open in the Windows browser through `wslview` from the apt `wslu`
  #   package; without it `az login` truncates the OAuth URL at the first `&`.
  # - Git auth for Azure Repos goes through the Windows Git Credential Manager,
  #   so WSL shares the Windows sign-in.
  home.sessionVariables = {
    BROWSER = "wslview";
    # Linux Chrome below, for tools that look it up (Lighthouse, Puppeteer).
    CHROME_PATH = lib.getExe pkgs.google-chrome;
  };

  # Google Chrome inside WSL (WSL only, never on the VPS hosts): headless and
  # WSLg runs for testing the web apps from the Linux side, e.g. Playwright /
  # DevTools against the user_dashboard dev server. Links from the shell still
  # open in the Windows browser via BROWSER=wslview. Unfree; flake.nix sets
  # allowUnfree for home-manager hosts.
  home.packages = [pkgs.google-chrome];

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

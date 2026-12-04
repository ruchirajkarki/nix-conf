{
  pkgs,
  lib,
  ...
}: let
  chrome = lib.getExe pkgs.google-chrome;
in {
  # WSL2 on the work PC. Windows-side tooling stays outside Nix:
  # - Azure CLI is installed from Microsoft's apt repo (/usr/bin/az).
  # - Links and logins (az login, gh auth, OAuth flows) open in the Ubuntu
  #   (Nix) Google Chrome below, shown on the Windows desktop through WSLg.
  #   Its localhost OAuth callbacks stay inside WSL.
  # - Git auth for Azure Repos goes through the Windows Git Credential Manager,
  #   so WSL shares the Windows sign-in.
  home.sessionVariables = {
    BROWSER = chrome;
    # For tools that look Chrome up (Lighthouse, Puppeteer).
    CHROME_PATH = chrome;
  };

  # Google Chrome inside WSL (WSL only, never on the VPS hosts): headless and
  # WSLg runs for testing the web apps from the Linux side, e.g. Playwright /
  # DevTools against the user_dashboard dev server. Links from the shell still
  # open in this Chrome too (BROWSER). Unfree; flake.nix sets
  # allowUnfree for home-manager hosts.
  home.packages = [pkgs.google-chrome];

  # xdg-open (used by many CLIs) asks xdg-settings / mimeapps for the browser.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "google-chrome.desktop";
      "x-scheme-handler/http" = "google-chrome.desktop";
      "x-scheme-handler/https" = "google-chrome.desktop";
      "x-scheme-handler/about" = "google-chrome.desktop";
      "x-scheme-handler/unknown" = "google-chrome.desktop";
      # Claude Code's login callback (desktop file installed by Claude Code).
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    };
  };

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

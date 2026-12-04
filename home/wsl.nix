{
  pkgs,
  lib,
  ...
}: let
  # Opens URLs in Windows Google Chrome (the owner's signed-in profile) rather
  # than whatever the Windows default browser is. Passing the URL as a direct
  # argument keeps OAuth URLs intact (cmd.exe-based openers cut them at `&`).
  # Falls back to wslview (Windows default browser) if Chrome is missing.
  wslChrome = pkgs.writeShellScriptBin "wsl-chrome" ''
    chrome="/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"
    if [ -x "$chrome" ]; then
      exec "$chrome" "$@" >/dev/null 2>&1 &
      exit 0
    fi
    exec wslview "$@"
  '';
in {
  # WSL2 on the work PC. Windows-side tooling stays outside Nix:
  # - Azure CLI is installed from Microsoft's apt repo (/usr/bin/az).
  # - Links and logins (az login, gh auth, OAuth flows) open in Windows Google
  #   Chrome through `wsl-chrome` below; `wslview` (apt `wslu`) is the fallback.
  # - Git auth for Azure Repos goes through the Windows Git Credential Manager,
  #   so WSL shares the Windows sign-in.
  home.sessionVariables = {
    BROWSER = "${wslChrome}/bin/wsl-chrome";
    # Linux Chrome below, for tools that look it up (Lighthouse, Puppeteer).
    CHROME_PATH = lib.getExe pkgs.google-chrome;
  };

  # Google Chrome inside WSL (WSL only, never on the VPS hosts): headless and
  # WSLg runs for testing the web apps from the Linux side, e.g. Playwright /
  # DevTools against the user_dashboard dev server. Links from the shell still
  # open in Windows Chrome via BROWSER=wsl-chrome. Unfree; flake.nix sets
  # allowUnfree for home-manager hosts.
  home.packages = [pkgs.google-chrome wslChrome];

  # xdg-open (used by many CLIs) asks xdg-settings / mimeapps for the browser.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "wsl-chrome.desktop";
      "x-scheme-handler/http" = "wsl-chrome.desktop";
      "x-scheme-handler/https" = "wsl-chrome.desktop";
      "x-scheme-handler/about" = "wsl-chrome.desktop";
      "x-scheme-handler/unknown" = "wsl-chrome.desktop";
      # Claude Code's login callback (desktop file installed by Claude Code).
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    };
  };
  xdg.desktopEntries.wsl-chrome = {
    name = "Chrome (Windows)";
    exec = "${wslChrome}/bin/wsl-chrome %u";
    mimeType = ["text/html" "x-scheme-handler/http" "x-scheme-handler/https"];
    terminal = false;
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

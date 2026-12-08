{username, ...}: {
  # Manages the Homebrew installation itself.
  nix-homebrew = {
    enable = true;
    user = username;
    autoMigrate = true;
  };

  # Manages what Homebrew installs: GUI apps and anything not in nixpkgs.
  # cleanup = "zap" uninstalls (and wipes app data of) anything removed here.
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "zap";
    };

    taps = [];
    masApps = {};

    brews = [
      # dev
      "biome"
      "go"
      "vercel"
      "mistral-vibe"
      "bitwarden-cli"
      "xcodes"

      # media / system
      "ffmpeg"
      "yt-dlp"
      "btop"
    ];

    casks = [
      # browsers
      "firefox"

      # dev
      "ghostty"
      # "visual-studio-code"  # disabled 2026-12-08 to save space
      # Cursor comes from nixpkgs (code-cursor, modules/packages.nix): the Homebrew
      # cask was renamed to grok-build-app (Grok Build.app) on 2026-12-05.
      # Docker Desktop GUI (Mercor Dawn task 001 uses it as a supporting app).
      # The CLI still comes from nixpkgs; colima stays available as the lean engine.
      "docker-desktop"
      "claude"
      "claude-code@latest"
      # T3 Code desktop (nightly channel, matches the app the owner runs).
      # First deploy: remove the hand-installed "/Applications/T3 Code (Nightly).app"
      # so brew can install over it; ~/.t3 (settings, threads) is untouched.
      "t3-code@nightly"
      "xcodes-app"

      # media / animation
      "iina"

      # productivity
      "raycast"
      "obsidian"
      "raindropio"
      "bitwarden"

      # utilities
      "jordanbaird-ice"
      "pearcleaner"
      "localsend"
      "free-download-manager"
      "tailscale-app"

      # game dev: Godot plus the toolchain it needs for Android export
      "godot"
      "temurin@17"
      "android-commandlinetools"
    ];
  };
}

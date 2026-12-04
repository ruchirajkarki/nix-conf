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
      "google-chrome"

      # dev
      "ghostty"
      "visual-studio-code"
      "claude"
      "claude-code@latest"
      # T3 Code desktop (nightly channel, matches the app the owner runs).
      # First deploy: remove the hand-installed "/Applications/T3 Code (Nightly).app"
      # so brew can install over it; ~/.t3 (settings, threads) is untouched.
      "t3-code@nightly"
      "xcodes-app"

      # media / animation
      "blender@lts"
      "iina"

      # music production
      "fl-studio"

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

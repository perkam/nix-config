{ username, ... }: {
  nix-homebrew = {
    enable = true;
    user = username;
    autoMigrate = true;
  };

  homebrew = {
    enable = true;

    brews = [ "ffmpeg" "ffmpegthumbnailer" ];

    casks = [
      "ghostty"
      "firefox"
      "google-chrome"
      "bitwarden"
      "slack"
      "spotify"
      "obsidian"
      "godot-mono"
      "dotnet-sdk" # Required by godot-mono
      "libreoffice"
      "whatsapp"
      "krita"
      "notion"
      "android-platform-tools"
      "android-studio"
      "scribus"
      "localsend"
      "vlc"
      "signal"
      "telegram"
      "keyclu"
      "blender"
      "excalidrawz"
      "obs"
      "visual-studio-code"
      "karabiner-elements"
      "inkscape"
      "nextcloud"
      "affinity"
      "antigravity-cli"
      "soundsource"
      "codex"
      "mactex-no-gui"
      "dbeaver-community"
    ];

    # Keep Homebrew's tap trust entry across activation cleanup.
    extraConfig = ''
      cask "nikitabobko/tap/aerospace", trusted: true
    '';

    onActivation.cleanup = "zap";
    onActivation.autoUpdate = true;
    onActivation.upgrade =
      false; # re-enable once aerospace fixes their 0.21.1-Beta cask (requires Ventura only)
  };
}

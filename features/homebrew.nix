{
  flake.modules.homeManager.macDesktop = {
    programs.zsh.shellAliases.add-cask = ''nvim "$NIX_CONFIG_DIR_PATH/features/homebrew.nix"'';
    home.sessionPath = [ "/Library/TeX/texbin" ];
  };
  flake.modules.darwin.desktop = { config, ... }: {
    nix-homebrew = {
      enable = true;
      user = config.system.primaryUser;
      autoMigrate = true;
    };

    homebrew = {
      enable = true;

      brews = [
        "ffmpeg"
        "ffmpegthumbnailer"
      ];

      casks = [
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
        "inkscape"
        "nextcloud"
        "affinity"
        "antigravity-cli"
        "soundsource"
        "codex"
        "mactex-no-gui"
        "dbeaver-community"
      ];

      onActivation.cleanup = "zap";
      # Keep routine rebuilds independent of Homebrew update checks.
      onActivation.autoUpdate = false;
      onActivation.upgrade = false; # re-enable once aerospace fixes their 0.21.1-Beta cask (requires Ventura only)
    };
  };
}

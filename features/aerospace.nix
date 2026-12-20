{
  flake.modules.darwin.desktop.homebrew.extraConfig = ''
    cask "nikitabobko/tap/aerospace", trusted: true
  '';
  flake.modules.homeManager.macDesktop = {
    home.file.".aerospace.toml" = {
      source = ./aerospace.toml;
    };
  };
}

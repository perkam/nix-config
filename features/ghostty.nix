{
  flake.modules.darwin.desktop.homebrew.casks = [ "ghostty" ];
  flake.modules.homeManager.macDesktop = {
    home.file.".config/ghostty/config" = {
      text = ''
        theme = Catppuccin Macchiato
        keybind = cmd+t=new_window
      '';
    };
  };
}

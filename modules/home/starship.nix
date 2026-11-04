# Starship prompt - replaces the oh-my-zsh theme set in shell/default.nix
{ lib, pkgs, ... }: {
  programs.starship = {
    enable = true;

    # Nerd Font icons from Starship's bundled preset, plus local tweaks
    settings = lib.recursiveUpdate (lib.importTOML
      "${pkgs.starship}/share/starship/presets/nerd-font-symbols.toml") {
        command_timeout = 1000;
        directory = {
          truncation_length = 4;
          truncate_to_repo = true;
        };
      };
  };

  programs.zsh.oh-my-zsh.theme = "";
}

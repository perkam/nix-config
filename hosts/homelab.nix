{ config, inputs, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.homeConfigurations.homelab = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
    modules = [
      hm.kacper
      hm.base
      hm.development
      hm.infrastructure
      hm.ai
      hm.tmux
      hm.koboStream
      {
        home.homeDirectory = "/home/kacper";
        home.stateVersion = "26.05";
        # TODO: Remove Snap dependency after migrating away from MicroK8s.
        home.sessionPath = [ "/snap/bin" ];
        programs.home-manager.enable = true;
        programs.zsh.dotDir = "/home/kacper";
        programs.zsh.shellAliases.rebuild = ''home-manager switch --flake "$NIX_CONFIG_DIR_PATH#homelab"'';
      }
    ];
  };
}

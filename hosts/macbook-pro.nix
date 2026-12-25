{ config, inputs, ... }:
let
  hm = config.flake.modules.homeManager;
  mac = config.flake.modules.darwin;
in
{
  flake.darwinConfigurations.kacpers-MacBook-Pro = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      inputs.nix-homebrew.darwinModules.nix-homebrew
      inputs.home-manager.darwinModules.home-manager
      mac.desktop
      {
        nixpkgs.hostPlatform = "aarch64-darwin";
        nixpkgs.config.allowUnfree = true;
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];
        system.stateVersion = 6;
        system.primaryUser = "kacper";
        users.users.kacper.home = "/Users/kacper";
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
          users.kacper = {
            imports = [
              hm.kacper
              hm.base
              hm.development
              hm.infrastructure
              hm.ai
              hm.desktop
              hm.macDesktop
              hm.obsidian
            ];
            home.homeDirectory = "/Users/kacper";
            home.stateVersion = "25.05";
            programs.pi-harness.extensions.voice.enable = true;
            programs.zsh.shellAliases.rebuild = ''sudo darwin-rebuild switch --flake "$NIX_CONFIG_DIR_PATH"'';
          };
        };
      }
    ];
  };
}

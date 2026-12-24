{ config, inputs, ... }:
let
  hm = config.flake.modules.homeManager;
  user = "nixos";
in
{
  flake.nixosConfigurations.wsl = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.nixos-wsl.nixosModules.default
      inputs.home-manager.nixosModules.home-manager
      ({ lib, pkgs, ... }: {
        nixpkgs.hostPlatform = "x86_64-linux";
        system.stateVersion = "26.11";
        nix.settings.experimental-features = [ "nix-command" "flakes" ];

        wsl = {
          enable = true;
          defaultUser = user;
          wslConf = {
            automount = {
              enabled = false;
              mountFsTab = false;
            };
            interop = {
              enabled = false;
              appendWindowsPath = false;
            };
          };
          interop.includePath = false;
        };

        programs.zsh.enable = true;
        users.users.${user}.shell = pkgs.zsh;

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "pre-wsl-hm";
          users.${user} = {
            imports = [
              hm.kacper
              hm.base
              hm.development
              hm.infrastructure
              hm.ai
            ];
            # Reuse the personal settings without renaming the installed account.
            home.username = lib.mkForce user;
            home.stateVersion = "26.11";
            programs.pi-harness.extensions.voice.enable = true;
            programs.zsh.shellAliases.rebuild = ''sudo nixos-rebuild switch --flake "$NIX_CONFIG_DIR_PATH#wsl"'';
          };
        };
      })
    ];
  };
}

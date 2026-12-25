{
  flake.modules.homeManager.obsidian =
    { lib, pkgs, ... }:
    let
      # This exception applies only to the package set used for Obsidian.
      obsidianPkgs = import pkgs.path {
        localSystem = pkgs.stdenv.hostPlatform;
        config.allowUnfreePredicate = pkg: lib.getName pkg == "obsidian";
      };
    in
    {
      programs.obsidian = {
        enable = true;
        package = obsidianPkgs.obsidian;
        cli.enable = true;
      };
    };
}

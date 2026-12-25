{
  flake.modules.homeManager.obsidian.programs.obsidian = {
    enable = true;
    cli.enable = true;
  };

  flake.modules.homeManager.obsidianHeadless =
    { lib, pkgs, ... }:
    let
      # Allow the unfree client without changing the host's default package set.
      headlessPkgs = import pkgs.path {
        localSystem = pkgs.stdenv.hostPlatform;
        config.allowUnfreePredicate = pkg: lib.getName pkg == "obsidian-headless";
      };
    in
    {
      home.packages = [ headlessPkgs.obsidian-headless ];
    };
}

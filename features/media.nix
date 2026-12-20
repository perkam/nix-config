{
  flake.modules.homeManager.desktop = { pkgs, ... }: {
    home.packages = [
      pkgs.scrcpy
      pkgs.imagemagick
    ];
  };
}

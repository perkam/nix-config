{
  flake.modules.homeManager.infrastructure = { pkgs, ... }: {
    home.packages = [
      pkgs.k9s
      pkgs.kubectl
    ];
  };
}

{
  flake.modules.homeManager.infrastructure = { pkgs, ... }: {
    home.packages = with pkgs; [
      awscli2
      age
      sops
      gnupg
      tcpdump
    ];
  };
}

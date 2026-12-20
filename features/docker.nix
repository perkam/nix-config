{
  flake.modules.homeManager = {
    infrastructure = { pkgs, ... }: { home.packages = [ pkgs.docker-client ]; };
    macDesktop = { pkgs, ... }: { home.packages = [ pkgs.colima ]; };
  };
}

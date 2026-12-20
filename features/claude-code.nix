{ inputs, ... }:
{
  flake.modules.homeManager.ai = { pkgs, ... }: {
    home.packages = [ inputs.claude-code-nix.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}

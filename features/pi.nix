{ inputs, ... }:
{
  flake.modules.homeManager.ai = {
    imports = [ inputs.pi-harness.homeModules.default ];
    programs.pi-harness.enable = true;
  };
}

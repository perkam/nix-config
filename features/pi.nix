{ inputs, ... }:
{
  flake.modules.homeManager.ai = {
    imports = [
      inputs.pi-harness.homeModules.default
      ../modules/home/pi
    ];
    programs.pi-harness.enable = true;
    programs.pi-harness.extensions.ketch.enable = true;
    programs.pi-harness.extensions.plan-mode.enable = true;
  };
}

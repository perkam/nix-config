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
    # Eden AI provider (pi-edenai) reads EDENAI_API_KEY from the environment.
    programs.pi-harness.extensions.edenai.enable = true;
  };
}

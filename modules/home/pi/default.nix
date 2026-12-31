{ config, ... }:
{
  # The harness owns extension deployment, dependencies, and generated settings.
  # Keep only this repository's global Pi instructions here.
  home.file.".pi/agent/AGENTS.md".text = builtins.replaceStrings
    [ "@NIX_CONFIG_DIR@" "@PI_HARNESS_DIR@" ]
    [
      "${config.home.homeDirectory}/projects/nix-config"
      config.programs.pi-harness.sourceDir
    ]
    (builtins.readFile ./AGENTS.md);
}

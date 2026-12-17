{ config, ... }:
{
  # Keep Pi's global instructions declarative; applies in every working directory.
  home.file.".pi/agent/AGENTS.md".text = builtins.replaceStrings
    [ "@NIX_CONFIG_DIR@" ]
    [ "${config.home.homeDirectory}/projects/nix-config" ]
    (builtins.readFile ./AGENTS.md);
}

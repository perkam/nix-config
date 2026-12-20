{
  # Use the packaged runtime, not whichever node happens to be on PATH.
  flake.modules.homeManager.ai = { pkgs, ... }: {
    home.packages = [ pkgs.pi-coding-agent ];
  };
}

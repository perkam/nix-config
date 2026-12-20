{
  flake.modules.homeManager.development.programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };
  # The fish integration test fails in the macOS sandbox.
  flake.modules.darwin.desktop.nixpkgs.overlays = [
    (_: prev: {
      direnv = prev.direnv.overrideAttrs (_: {
        doCheck = false;
      });
    })
  ];
}

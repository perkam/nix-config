{
  flake.modules.homeManager.macDesktop.programs.opencode = {
    enable = true;
    settings.plugin = [ "opencode-gemini-auth@latest" ];
  };
}

{
  flake.modules.darwin.desktop = {
    launchd.agents.spotify = {
      serviceConfig = {
        ProgramArguments = [
          "/usr/bin/open"
          "-a"
          "Spotify"
        ];
        RunAtLoad = true;
      };
    };
  };
}

{
  flake.modules.homeManager.base.programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      search_mode = "daemon-fuzzy";
      filter_mode = "global";
      enter_accept = true;
      sync.records = true;
      sync_frequency = "5m";
      daemon = {
        enabled = true;
        autostart = true;
      };
    };
  };
}

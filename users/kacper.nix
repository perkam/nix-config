{
  flake.modules.homeManager.kacper = {
    home.username = "kacper";
    programs.git.settings.user = {
      name = "Kacper Kaminski";
      email = "corgodev@gmail.com";
    };
    programs.atuin.settings.sync_address = "https://atuin.homelab.corgo.dev";
  };
}

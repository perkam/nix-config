# SSH client configuration
# `settings` keys are Host patterns; option names are the upstream OpenSSH
# directive names (see `man ssh_config`), written verbatim to ~/.ssh/config.
{
  flake.modules.homeManager.base =
    { lib, pkgs, ... }:
    let
      gitHost = host: key: {
        HostName = lib.mkDefault host;
        User = lib.mkDefault "git";
        IdentityFile = lib.mkDefault "~/.ssh/id_ed25519_${key}";
        IdentitiesOnly = true;
      };
    in
    {
      # macOS supplies its own agent. Private keys stay outside the Nix store.
      services.ssh-agent.enable = pkgs.stdenv.hostPlatform.isLinux;

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings = {
          # Global defaults applied to all hosts
          "*" = {
            ServerAliveInterval = 60; # send keepalive every 60s (avoids dropped idle connections)
            ServerAliveCountMax = 3; # drop after 3 missed keepalives (~3 min)
            Compression = true; # compress traffic (helpful on slow/VPN links)
            AddKeysToAgent = "8h";
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
            IgnoreUnknown = "UseKeychain";
            UseKeychain = "yes";
          };

          github-corgodev = gitHost "github.com" "github_corgodev";
          github-perkam = gitHost "github.com" "github_perkam";
          gitea = gitHost "gitea.homelab.corgo.dev" "gitea" // {
            Port = 30022;
          };
          pi = {
            HostName = "192.168.0.100";
            User = "admin";
          };
          homelab = {
            HostName = "192.168.0.134";
            User = "kacper";
          };
          mac-homelab = {
            User = "mac-homelab";
            HostName = "192.168.0.26";
          };
        };
      };
    };
}

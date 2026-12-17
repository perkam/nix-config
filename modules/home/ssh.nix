# SSH client configuration
# `settings` keys are Host patterns; option names are the upstream OpenSSH
# directive names (see `man ssh_config`), written verbatim to ~/.ssh/config.
{ ... }: {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      # Global defaults applied to all hosts
      "*" = {
        ServerAliveInterval = 60; # send keepalive every 60s (avoids dropped idle connections)
        ServerAliveCountMax = 3; # drop after 3 missed keepalives (~3 min)
        Compression = true; # compress traffic (helpful on slow/VPN links)
        AddKeysToAgent = "yes"; # auto-load keys into ssh-agent on first use
      };

      homelab = {
        HostName = "192.168.0.134";
      };
      mac-homelab = {
        User = "mac-homelab";
        HostName = "192.168.0.26";
      };
    };
  };
}

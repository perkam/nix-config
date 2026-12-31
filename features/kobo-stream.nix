# Paperterm stream for the homelab server.
#
# `kobo stream init` is intentionally manual: it talks to the Kobo over SSH
# and writes private pairing/certificate state on the server and reader. It
# must not run during Nix activation.
#
# Debian/system-level steps are also manual because Home Manager only manages
# the user account (see README.md, "Debian continues to manage system
# services"). On the homelab host:
#
#   # Allow Paperterm only through the WireGuard interface/subnet.
#   sudo ufw allow in on wg0 from 10.95.47.0/24 to any port 9332 proto tcp comment 'Paperterm'
#   sudo ufw status numbered
#
#   # Start the user service at boot, without an interactive login.
#   sudo loginctl enable-linger kacper
#
# Then pair once as kacper if not already paired (the reader must be reachable
# at its current LAN address):
#
#   kobo stream init --device 192.168.0.85 --host 10.95.47.1 --host 192.168.0.134
#
# Include the current LAN address as a second --host too: kobo 0.3.92 renews
# the certificate to the current LAN address on startup and drops numeric
# addresses that are not named there. If the LAN address is not in the
# certificate, the WireGuard address 10.95.47.1 gets dropped on the next
# session. The reader is given the first host (10.95.47.1).
#
# The service below runs as kacper and reattaches to a persistent `kobo` tmux
# session on every start/restart, so the shell survives Paperterm reconnects
# and `kobo-stream.service` restarts. A full host reboot still recreates a
# fresh tmux session. The tmux socket lives under ~/.local/state so it is
# independent of the default tmux server and any TMUX_TMPDIR differences.
# Attach locally with:
#
#   tmux -S ~/.local/state/kobo-stream/tmux.sock attach -t kobo
#
{
  flake.modules.homeManager.koboStream =
    { config, pkgs, ... }:
    let
      kobo = "${config.home.homeDirectory}/.local/bin/kobo";
      tmux = "${pkgs.tmux}/bin/tmux";
      shell = "${pkgs.zsh}/bin/zsh";
      socket = "${config.home.homeDirectory}/.local/state/kobo-stream/tmux.sock";
    in
    {
      systemd.user.services.kobo-stream = {
        Unit = {
          Description = "Paperterm stream attached to tmux session kobo";
        };
        Service = {
          Type = "simple";
          WorkingDirectory = config.home.homeDirectory;
          ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${config.home.homeDirectory}/.local/state/kobo-stream";
          Environment = [
            "PATH=${config.home.profileDirectory}/bin:${config.home.homeDirectory}/.local/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
            "SHELL=${shell}"
          ];
          ExecStart = "${kobo} stream --interactive -- ${tmux} -S ${socket} new-session -A -s kobo -c ${config.home.homeDirectory}";
          Restart = "always";
          RestartSec = "3s";
          # Keep the tmux server/session alive when kobo stream itself is
          # stopped or restarted.
          KillMode = "process";
        };
        Install.WantedBy = [ "default.target" ];
      };
    };
}

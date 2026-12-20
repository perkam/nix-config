{
  # Retain the Mac's existing tools until its projects have their own dev shells.
  flake.modules.homeManager.macDesktop = { pkgs, ... }: {
    home.packages = [
      pkgs.asdf-vm
      pkgs.nodejs
      pkgs.nmap
    ];
    home.sessionPath = [ "\${ASDF_DATA_DIR:-$HOME/.asdf}/shims" ];
  };
}

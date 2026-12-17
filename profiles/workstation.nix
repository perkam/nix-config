# Workstation profile - development machines with full LSP, GUI tools, etc.
# Extends base profile with dev packages and full neovim
{
  pkgs,
  pkgs-unstable,
  username,
  ...
}:
{
  imports = [
    ./base.nix
    ../modules/shared/fonts.nix
  ];

  # Dev tools for workstations
  environment.systemPackages = with pkgs; [
    lazygit
    gh
    claude-code
    imagemagick
    nmap # provides ncat for Godot LSP connection
    uv
    just
    age
    sops
    file
    nodejs
    awscli2
    asdf-vm # NOT `asdf` — that is the Common Lisp build library
    docker-client
    colima
    gnupg
    pi-coding-agent
  ];

  # Extend home-manager config for workstations
  home-manager.users.${username} = { pkgs, ... }: {
    imports = [
      ../modules/home/neovim
      ../modules/home/starship.nix
      ../modules/home/yazi.nix
    ];

    # Workstation-specific packages
    home.packages = with pkgs; [ scrcpy ];

    # OpenCode AI assistant
    programs.opencode = {
      enable = true;
      settings = {
        plugin = [ "opencode-gemini-auth@latest" ];
      };
    };
  };
}

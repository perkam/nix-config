# Fonts - system-level, works on both nix-darwin and NixOS
{ pkgs, ... }: {
  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];
}

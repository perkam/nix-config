# Full neovim configuration with LSP servers, formatters, and tools
# For workstation machines
{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    # No Ruby/Python remote plugins in use (Lua config) — adopt the new
    # home-manager defaults explicitly to silence the stateVersion warning.
    withRuby = false;
    withPython3 = false;

    # LSP servers, formatters, and tools installed via nix (no Mason needed)
    extraPackages = with pkgs; [
      # LSP servers
      lua-language-server # Lua
      nixd # Nix
      typescript-language-server # JavaScript/TypeScript
      pyright # Python
      bash-language-server # Bash
      terraform-ls # Terraform
      gopls # Go
      omnisharp-roslyn # C#

      # Formatters & linters
      stylua # Lua formatter
      prettierd # JS/TS/JSON/YAML/MD formatter
      black # Python formatter
      ruff # Python linter/formatter
      shfmt # Shell formatter
      shellcheck # Shell linter
      gofumpt # Go formatter
      gotools # Go tools (goimports)
      csharpier # C# formatter
      nixfmt # Nix formatter (official RFC 166 style)

      # Tools needed by plugins
      ripgrep
      fd
      tree-sitter
      nmap # Provides ncat for Godot LSP connection
    ];
  };

  # Symlink the nvim config directory
  home.file.".config/nvim" = {
    source = ./.;
    recursive = true;
    # Exclude nix files from being copied
    onChange = ''
      rm -f ~/.config/nvim/default.nix ~/.config/nvim/minimal.nix
    '';
  };
}

# Full neovim configuration with LSP servers, formatters, and tools
# Shared by standalone and system-integrated Home Manager.
{
  flake.modules.homeManager.base =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      home.packages = lib.optional (!config.programs.neovim.enable) pkgs.vim;
    };
  flake.modules.homeManager.development = { pkgs, ... }: {
    programs.git.settings.core.editor = "nvim";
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
        stdenv.cc # C compiler for Tree-sitter parser builds
        ripgrep
        fd
        tree-sitter
        nmap # Provides ncat for Godot LSP connection
      ];
    };

    # Link only the Lua config; leave plugin-generated files writable.
    xdg.configFile."nvim/init.lua".source = ./init.lua;
    xdg.configFile."nvim/lua" = {
      source = ./lua;
      recursive = true;
    };
  };
}

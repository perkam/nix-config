{
  flake.modules.homeManager = {
    base = { pkgs, ... }: {
      home.packages = with pkgs; [
        jq
        fd
        ripgrep
        bat
        glow
        file
      ];
      programs.zoxide = {
        enable = true;
        enableZshIntegration = true;
      };
    };
    development = { pkgs, ... }: {
      home.packages = [
        pkgs.just
        pkgs.uv
      ];
    };
  };
}

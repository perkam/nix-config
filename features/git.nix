{
  flake.modules.homeManager = {
    base = {
      programs.git = {
        enable = true;
        ignores = [
          ".aider.*"
          ".DS_Store"
          "Thumbs.db"
          "*.swp"
          "*.swo"
        ];
        settings = {
          init.defaultBranch = "main";
          pull.rebase = true;
          push.autoSetupRemote = true;
          core.autocrlf = "input";
        };
      };
      programs.delta = {
        enable = true;
        options = {
          navigate = true;
          light = false;
          line-numbers = true;
        };
      };
    };
    development = { pkgs, ... }: {
      home.packages = [
        pkgs.lazygit
        pkgs.gh
      ];
    };
  };
}

# Yazi file manager
{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    let
      # Plugins declare a minimum Yazi version, so bump this rev together with the
      # package below. This is the newest commit that supports Yazi 26.1.22.
      yazi-plugins = pkgs.fetchFromGitHub {
        owner = "yazi-rs";
        repo = "plugins";
        rev = "4ffa48f33465c22cce48c5d506295a3eb27c1979";
        hash = "sha256-wr5QL493A175dRjYSyYpMMJax1RKWaZ3jAdFdL3XXTw=";
      };
    in
    {
      programs.yazi = {
        enable = true;
        enableZshIntegration = true;
        shellWrapperName = "y";

        settings = {
          mgr = {
            show_hidden = true;
          };
          preview = {
            max_width = 1000;
            max_height = 1000;
          };
        };

        plugins = {
          chmod = "${yazi-plugins}/chmod.yazi";
          full-border = "${yazi-plugins}/full-border.yazi";
          toggle-pane = "${yazi-plugins}/toggle-pane.yazi";
          starship = pkgs.fetchFromGitHub {
            owner = "Rolv-Apneseth";
            repo = "starship.yazi";
            rev = "ea92cf49380466f07231c952b409831e6afd2156";
            hash = "sha256-Jvoc/7YaOOppu8K2lJaVgiuBIyanRHHjEA6ZvnrFtiQ=";
          };
        };

        initLua = ''
          require("full-border"):setup()
          require("starship"):setup()
        '';

        keymap = {
          mgr.prepend_keymap = [
            {
              on = "T";
              run = "plugin toggle-pane max-preview";
              desc = "Maximize or restore the preview pane";
            }
            {
              on = [
                "c"
                "m"
              ];
              run = "plugin chmod";
              desc = "Chmod on selected files";
            }
            {
              on = "y";
              run = [
                ''shell -- if [ "$(uname)" = "Darwin" ]; then echo -n %s | pbcopy; else echo %s | xclip -i -selection clipboard -t text/uri-list; fi''
                "yank"
              ];
            }
          ];
        };
      };
    };
}

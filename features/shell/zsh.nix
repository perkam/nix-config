# Core zsh configuration - cross-platform
{
  flake.modules.homeManager.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      flakeDir = config.flakeDir;
      checkout =
        if lib.hasPrefix "~/" flakeDir then
          "${config.home.homeDirectory}/${lib.removePrefix "~/" flakeDir}"
        else
          flakeDir;
    in
    {
      options.flakeDir = lib.mkOption {
        type = lib.types.str;
        default = "~/projects/nix-config";
        description = "Checkout used by the interactive maintenance aliases.";
      };
      config.home.sessionPath = [
        "$HOME/bin"
        "$HOME/.local/bin"
      ];
      config.programs.zsh = {
        enable = true;

        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;

        history = {
          size = 10000;
          ignoreDups = true;
          share = true;
        };

        # Cross-platform aliases
        shellAliases = {
          nix-config = ''(builtin cd -- "$NIX_CONFIG_DIR_PATH" && nvim)'';
          update = ''nix flake update --flake "$NIX_CONFIG_DIR_PATH"'';
          cd = "z";
        };

        initContent = ''
          NIX_CONFIG_DIR_PATH=${lib.escapeShellArg checkout}
          export LANG="en_US.UTF-8"
          export SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt"

          cat() {
            # Format only single-file previews at an interactive terminal.
            if [[ ! -o interactive || ! -t 0 || ! -t 1 || $# -ne 1 || $1 == -* || ! -f $1 ]]; then
              command cat "$@"
              return
            fi

            case "''${1:l}" in
              *.md|*.markdown)
                if (( $+commands[glow] )); then
                  command glow -p "$1"
                  return
                fi
                ;;
            esac

            if (( $+commands[bat] )); then
              command bat --paging=never "$1"
            else
              command cat "$@"
            fi
          }
        ''
        + lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
          # TODO: find or create some utility/cli/wrapper to keep track and document custom utilities
          ports() {
            (
              echo 'PROC PID USER x IPV x x PROTO BIND PORT'
              (
                sudo lsof +c 15 -iTCP -sTCP:LISTEN -P -n | tail -n +2
                sudo lsof +c 15 -iUDP -P -n | tail -n +2 | grep -Ev ' (127\.0\.0\.1|\[::1\]):'
              ) | sed -E 's/ ([^ ]+):/ \1 /' | sort -k8,8 -k5,5 -k1,1 -k10,10n
            ) | awk '{ printf "%-16s %-6s %-9s %-5s %-7s %s:%s\n",$1,$2,$3,$5,$8,$9,$10 }'
          }
        '';

        oh-my-zsh.enable = true;
      };
    };
}

{
  flake.modules.darwin.desktop.homebrew.casks = [ "karabiner-elements" ];
  flake.modules.homeManager.macDesktop = { config, lib, pkgs, ... }: {
    # Keep the declarative source separate: Karabiner must be able to save its
    # live configuration, so karabiner.json itself must not link into the store.
    home.file.".config/karabiner/karabiner.json.nix".text = builtins.toJSON {
      global = {
        check_for_updates_on_startup = true;
        show_in_menu_bar = true;
        show_profile_name_in_menu_bar = false;
      };
      profiles = [
        {
          name = "Default profile";
          selected = true;
          parameters.delay_milliseconds_before_open_device = 1000;
          simple_modifications = [ ];
          fn_function_keys = [ ];
          complex_modifications.rules = [ ];
          virtual_hid_keyboard.keyboard_type_v2 = "ansi";
          devices = [
            {
              # USB Gaming Keyboard (SEMICO) - VID: 6700, PID: 38405
              identifiers = {
                is_keyboard = true;
                vendor_id = 6700;
                product_id = 38405;
              };
              simple_modifications = [
                {
                  from.key_code = "right_command";
                  to = [ { key_code = "right_control"; } ];
                }
              ];
            }
          ];
        }
      ];
    };

    # Run after linkGeneration so Home Manager removes the old managed symlink
    # before we install its writable replacement. Nix wins on each activation;
    # GUI edits remain writable but are not imported back into this repository.
    home.activation.installKarabinerConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      (
        target="$HOME/.config/karabiner/karabiner.json"
        source=${lib.escapeShellArg config.home.file.".config/karabiner/karabiner.json.nix".source}
        if [[ -L "$target" ]] || ! ${pkgs.coreutils}/bin/cmp -s "$source" "$target" || [[ ! -w "$target" ]]; then
          if [[ -n "''${DRY_RUN:-}" ]]; then
            echo "Would install writable Karabiner configuration at $target"
          else
            ${pkgs.coreutils}/bin/mkdir -p "$(dirname "$target")"
            tmp=$(${pkgs.coreutils}/bin/mktemp "$target.XXXXXXXX")
            trap '${pkgs.coreutils}/bin/rm -f "$tmp"' EXIT
            ${pkgs.coreutils}/bin/install -m 600 "$source" "$tmp"
            ${pkgs.coreutils}/bin/mv -f "$tmp" "$target"
          fi
        fi
      )
    '';
  };
}

{
  flake.modules.homeManager.macDesktop =
    { lib, pkgs, ... }:
    let
      # AppleScript that opens files in Neovim via Ghostty
      # Uses Ghostty's native AppleScript API (requires Ghostty 1.3.0+)
      # - "on run" handles launching from Spotlight or double-click (opens nvim in home dir)
      # - "on open" handles files passed via "Open With" or drag-and-drop
      openInNeovimScript = pkgs.writeText "neovim.applescript" ''
        -- Launch from Spotlight or double-click: open nvim in home directory
        on run
            set homeDir to POSIX path of (path to home folder)

            tell application "Ghostty"
                activate
                set cfg to new surface configuration
                set initial working directory of cfg to homeDir
                set win to new window with configuration cfg
                set t to terminal 1 of selected tab of win
                input text "nvim" to t
                send key "enter" to t
            end tell
        end run

        -- Open With / drag-and-drop: open nvim with the files
        on open theFiles
            set file_list to ""
            set workingDir to ""

            repeat with theFile in theFiles
                set filePath to POSIX path of theFile
                set file_list to file_list & " " & quoted form of filePath

                -- Set working directory to parent of first file
                if workingDir is "" then
                    set workingDir to do shell script "dirname " & quoted form of filePath
                end if
            end repeat

            tell application "Ghostty"
                activate
                set cfg to new surface configuration
                set initial working directory of cfg to workingDir
                set win to new window with configuration cfg
                set t to terminal 1 of selected tab of win
                input text "nvim" & file_list to t
                send key "enter" to t
            end tell
        end open
      '';

      neovimIcon = ./neovim.icns;
      # Bump the recipe version if the compilation/installation procedure changes.
      appInputs = builtins.hashString "sha256" (
        "${openInNeovimScript}:${builtins.hashFile "sha256" neovimIcon}:recipe-v1"
      );
    in
    {
      # Activation script to build and install the app
      # We build during activation because osacompile requires macOS system tools
      # that aren't available in the Nix sandbox
      home.activation.installOpenInNeovim = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [[ -z "''${DRY_RUN:-}" ]]; then
          APP_PATH="$HOME/Applications/Neovim.app"
          STAMP_PATH="$APP_PATH/Contents/Resources/.nix-inputs"
          if [ -x "$APP_PATH/Contents/MacOS/applet" ] \
            && [ -f "$APP_PATH/Contents/Info.plist" ] \
            && [ -f "$APP_PATH/Contents/Resources/Scripts/main.scpt" ] \
            && [ -f "$APP_PATH/Contents/Resources/applet.icns" ] \
            && printf '%s\n' '${appInputs}' | cmp -s - "$STAMP_PATH"; then
            echo "Neovim.app is up to date; skipping compilation"
          else
            mkdir -p "$HOME/Applications"
            # Don't remove the working app if Ghostty's AppleScript API is unavailable.
            tmp=$(mktemp -d "$HOME/Applications/.nvim.XXXXXXXX")
            /usr/bin/osacompile -o "$tmp/Neovim.app" "${openInNeovimScript}"
            cp "${neovimIcon}" "$tmp/Neovim.app/Contents/Resources/applet.icns"
            rm -rf "$HOME/Applications/Neovim.app" "$HOME/Applications/OpenInNeovim.app"
            mv "$tmp/Neovim.app" "$HOME/Applications/Neovim.app"
            rmdir "$tmp"
            touch "$HOME/Applications/Neovim.app"
            # Record inputs only after successful installation.
            printf '%s\n' '${appInputs}' > "$STAMP_PATH"
          fi
        fi
      '';
    };
}

{
  flake.modules.homeManager.tmux =
    { pkgs, ... }:
    {
      programs.tmux = {
        enable = true;
        # Keep the existing default prefix (Ctrl+b).
        shortcut = "b";
        mouse = true;
        historyLimit = 20000;
        extraConfig = ''
          # Forward modified keys to Pi using CSI-u. tmux 3.8 still asks the outer
          # terminal for xterm extended keys, not Kitty keyboard reporting.
          # TODO: Once https://github.com/tmux/tmux/pull/5615 is merged and shipped,
          # test Kitty negotiation and Shift+Enter in Pi over SSH from Windows Terminal.
          # Until then, use Ctrl+J for newlines in Pi inside tmux.
          set -s extended-keys on
          set -s extended-keys-format csi-u

          # Let Pi (and other apps in panes) forward OSC 52 writes to the local clipboard over SSH.
          set -s set-clipboard on

          bind-key '"' split-window -v -c '#{pane_current_path}'
          bind-key '%' split-window -h -c '#{pane_current_path}'

          # which-key puts splits under Windows; also offer them under Panes.
          set -ag @wk_menu_panes ' "Split side-by-side" "/" "split-window -h -c #{q:pane_current_path}" "Split top/bottom" "-" "split-window -v -c #{q:pane_current_path}"'
        '';
        plugins = [
          {
            plugin = pkgs.tmuxPlugins.tmux-which-key;
            # The plugin generates its menu at startup; the Nix store is read-only.
            extraConfig = "set -g @tmux-which-key-xdg-enable 1";
          }
        ];
      };
    };
}

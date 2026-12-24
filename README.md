# Personal Nix configuration

| Target | Integration | Source |
| --- | --- | --- |
| `homelab` | Standalone Home Manager on x86-64 Debian | `hosts/homelab.nix` |
| `kacpers-MacBook-Pro` | nix-darwin with integrated Home Manager on Apple Silicon | `hosts/macbook-pro.nix` |
| `wsl` | NixOS-WSL with integrated Home Manager on x86-64 | `hosts/wsl.nix` |

## Where changes go

`flake.nix` uses [flake-parts](https://flake.parts/) and [import-tree](https://github.com/denful/import-tree) to discover top-level modules in three directories. **Add new files to Git** or the flake won't see them. Discovery registers contributions; it doesn't enable every feature on every machine.

- **`features/`** — one concern per file or folder. Files contribute to `flake.modules.homeManager.<capability>` or `flake.modules.darwin.<capability>`. Several files can contribute to one capability; one feature can target several capabilities or configuration systems. For example `git.nix` contributes Git to `base` and LazyGit and GitHub CLI to `development`. `ghostty.nix` contributes both a Homebrew cask and user configuration.
- **`users/`** — identity and personal settings, e.g. Git author and Atuin server. Never store private keys or tokens here.
- **`hosts/`** — select the user and named capabilities, set state versions, and define integration-specific settings. A new host does not need a flake entry. Keep state versions unchanged during routine updates.

All hosts select `kacper`, `base`, `development`, `infrastructure` and `ai`. The Mac also selects `desktop`, `macDesktop` and nix-darwin's separate `desktop` module. The homelab's underlying OS continues to manage system services. WSL reuses Kacper's personal settings while keeping the installed `nixos` account.

| Change | Edit |
| --- | --- |
| Small everyday CLI tool | `features/shell/utilities.nix` |
| Git, SSH, editor | `features/git.nix`, `features/ssh.nix`, `features/neovim/` |
| Kubernetes or Docker clients | `features/kubernetes.nix`, `features/docker.nix` |
| New feature with its own settings | Add `features/<name>.nix` and contribute to an existing capability |
| Mac app without additional settings | `features/homebrew.nix` |
| Project-specific compiler or runtime | The project's own development shell, not a shared capability |

For example, to add tmux to development environments:

```nix
# features/tmux.nix
{
  flake.modules.homeManager.development.programs.tmux = {
    enable = true;
    mouse = true;
  };
}
```

Find contributions with `rg 'development' features/`. Inspect the actual package list with:

```sh
nix eval --json .#homeConfigurations.homelab.config.home.packages --apply 'map (p: p.name)'
nix eval --json .#darwinConfigurations.kacpers-MacBook-Pro.config.home-manager.users.kacper.home.packages --apply 'map (p: p.name)'
```

## Pi extensions

`features/pi.nix` imports `pi-harness` for the `ai` capability. The harness owns Pi, extension source, dependencies and generated settings. The Mac and WSL hosts opt into local voice input; homelab does not. A first voice-enabled build can fetch the pinned ~142 MiB multilingual Whisper model; review and approve that download before building.

On WSL, microphone capture uses WSLg audio. Hold-Space is enabled by default when Pi negotiates the Kitty keyboard protocol, including in recent Windows Terminal versions. Otherwise, run `/voice` to start recording and `/voice` again to stop. Set `programs.pi-harness.extensions.voice.holdToTalk = "off";` to start in manual mode.

Update with `nix flake update pi-harness`, review the lock change and rebuild. For live editing on a trusted machine, clone the harness to `~/projects/pi-harness`, set `programs.pi-harness.development = true;` in its Home Manager configuration and rebuild once. Use `/reload` for subsequent TypeScript edits, and `/voice status` to check the local setup. Pinned mode needs no checkout. Neither mode forwards audio over SSH.

## Validate before switching

Install Nix with `nix-command` and `flakes` enabled. Run from `~/projects/nix-config` (or set the Home Manager `flakeDir` option to your checkout for shell shortcuts).

```sh
nix flake check --all-systems --no-build  # evaluate hosts and assertions
nix flake check -L                       # build checks for the current platform
```

`checks.nix` also checks baseline vs development, generated shell and SSH configuration and CLI startup on Linux. Nix may warn about the nonstandard `modules` output; this is the flake-parts registry. Cross-platform evaluation is not a native build or an activation test.

### Debian

```sh
nix build --no-update-lock-file .#homeConfigurations.homelab.activationPackage
DRY_RUN=1 ./result/activate
# Only after reviewing conflicts and backing up any existing config:
HOME_MANAGER_BACKUP_EXT=pre-hm ./result/activate
```

Use a fresh backup extension if that suffix is already taken. Keep a second SSH session open. Review `~/.gitconfig` separately: it can override managed Git settings. SSH client identities use `~/.ssh/id_ed25519_{github_corgodev,github_perkam,gitea}` on each host. Generate unique keys locally. The SSH agent lifetime for keys added by SSH is eight hours.

The Nix profile may take precedence over manual Pi, Docker and Snap installations. Compare `which -a pi docker kubectl k9s` in a fresh shell. Pi is pinned by nixpkgs, not the native updater. Use `microk8s kubectl` for the older local cluster if the packaged client is outside the supported one-minor-version skew.

#### Nix store cleanup on Debian

`hosts/homelab.nix` enables a weekly user timer after a Home Manager switch. It removes Home Manager rollback generations older than 14 days (except the active one), then garbage-collects unreferenced store paths. To keep the timer running without an SSH session, enable lingering for your user:

```sh
sudo loginctl enable-linger "$USER"
systemctl --user list-timers nix-store-cleanup.timer
```

Home Manager does not manage the system daemon. Install the separate daemon settings from the repo root:

```sh
sudo install -m 0644 hosts/homelab/nix-storage.conf /etc/nix/nix-storage.conf
sudoedit /etc/nix/nix.conf
```

Add `include /etc/nix/nix-storage.conf` at the end of `nix.conf`, keeping existing settings. Then run `sudo systemctl restart nix-daemon.service`. The settings enable deduplication and trigger build-time GC below 10 GiB of free space, aiming for 20 GiB; they do not cap the size of the store.

### MacBook

On the Mac, run the native checks above, then build before switching:

```sh
nix build .#darwinConfigurations.kacpers-MacBook-Pro.system
# After reviewing Homebrew changes and backing up existing dotfiles:
sudo darwin-rebuild switch --flake .#kacpers-MacBook-Pro
```

Homebrew cleanup is `zap`: review installed casks before switching. Test the Keychain, login items, Ghostty/Neovim app and permissions on macOS. Neovim downloads plugins and parsers on first use.

### NixOS-WSL

See [Windows setup](windows/README.md#nixos-wsl-host) for the first build and switch, Windows-drive settings, and rollback.

### Everyday commands

`nix-config` opens the checkout, `update` updates the shared lockfile without activation, and `rebuild` switches the current host. Review lockfile changes and run checks before rebuilding.

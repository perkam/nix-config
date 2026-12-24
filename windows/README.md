# Windows Configuration

This directory contains documentation and scripts for Windows machines.

Since Nix doesn't run natively on Windows, this directory stores:
- Manual setup instructions
- PowerShell scripts for configuration
- Links to Windows-specific tools

## Setup Steps

1. Install Windows Package Manager (winget)
2. Install Windows Terminal
3. Install development tools via winget
4. Configure WSL2 if needed (can use NixOS in WSL)

## Tools to Install

```powershell
# Terminal and shell
winget install Microsoft.WindowsTerminal

# Development
winget install Git.Git
winget install Microsoft.VisualStudioCode

# Browsers
winget install Mozilla.Firefox
winget install Google.Chrome
```

## WSL2 with NixOS

See [NixOS-WSL](https://github.com/nix-community/NixOS-WSL) for installation.

### NixOS-WSL host

The `wsl` target is for an existing x86-64 NixOS-WSL distro with user `nixos` and system state version `26.11`. It keeps `/home/nixos` and uses integrated Home Manager. Keep the checkout in the distro's filesystem at `~/projects/nix-config`, not on a Windows drive.

```sh
cd ~/projects/nix-config
# Use path: for the first build/switch if Git isn't installed in the distro yet.
nix build --no-update-lock-file "path:$PWD#nixosConfigurations.wsl.config.system.build.toplevel"
# After reviewing the result and backing up existing dotfiles:
sudo nixos-rebuild switch --flake "path:$PWD#wsl"
```

A `path:` flake copies untracked files into the Nix store too, so keep private keys and other secrets outside the checkout. Once the files are tracked and Git is available, use the usual `.#wsl` flake reference instead.

Home Manager uses `.pre-wsl-hm` backups for conflicting files. If that suffix already exists for a conflict, move the older backup aside first. Keep `/etc/nixos/configuration.nix` as a fallback and review any existing Pi and shell settings before switching.

The host disables Windows drive automounts, WSL's startup processing of `/etc/fstab`, launching Windows executables from Linux, and importing Windows `PATH` entries. WSL-managed integration mounts can still appear; these options don't make WSL a security boundary or prevent a privileged user from manually mounting a drive.

After switching, close work in this distro and run from Windows PowerShell (replace `NixOS` with the distro name from `wsl --list --quiet` if different):

```powershell
wsl --terminate NixOS
wsl -d NixOS --cd '~'
```

In the new Linux session, `findmnt -rn -o TARGET,SOURCE,FSTYPE | grep -Ei 'drvfs|^/mnt/[a-z] '` should produce no output. If the new system causes trouble, run `sudo nixos-rebuild switch --rollback` in the distro, then terminate and reopen it again so WSL reloads its settings.

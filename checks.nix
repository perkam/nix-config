{
  config,
  inputs,
  lib,
  ...
}:
let
  linux = inputs.nixpkgs.legacyPackages.x86_64-linux;
  hm = config.flake.modules.homeManager;
  homelab = config.flake.homeConfigurations.homelab;
  mac = config.flake.darwinConfigurations.kacpers-MacBook-Pro;
  wsl = config.flake.nixosConfigurations.wsl;
  baseline = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = linux;
    modules = [
      hm.base
      hm.kacper
      {
        home.homeDirectory = "/home/kacper";
        home.stateVersion = "26.05";
      }
    ];
  };

  hasPackage = c: name: lib.any (pkg: lib.getName pkg == name) c.home.packages;

  # Force option checks across hosts even when only Linux can build locally.
  checkHome =
    c: isMac: rebuildCommand:
    let
      enabled = names: lib.all (name: c.programs.${name}.enable) names;
    in
    assert enabled [
      "git"
      "delta"
      "zsh"
      "ssh"
      "starship"
      "atuin"
      "zoxide"
      "direnv"
      "neovim"
    ];
    assert c.programs.pi-harness.enable;
    assert (c.home.file ? ".pi/agent/extensions/voice") == isMac;
    assert (c.home.file ? ".pi/agent/voice.json") == isMac;
    assert c.programs.git.settings.user.name == "Kacper Kaminski";
    assert c.programs.atuin.settings.daemon.autostart;
    assert c.programs.ssh.settings."*".data.AddKeysToAgent == "8h";
    assert c.services.ssh-agent.enable == (!isMac);
    assert c.programs.yazi.enable == isMac;
    assert !c.programs.opencode.enable;
    assert (c.home.activation ? installOpenInNeovim) == isMac;
    assert lib.hasInfix rebuildCommand c.programs.zsh.shellAliases.rebuild;
    true;

  checkMac =
    c:
    let
      user = c.home-manager.users.kacper;
      voice = builtins.fromJSON (
        builtins.unsafeDiscardStringContext user.home.file.".pi/agent/voice.json".text
      );
    in
    assert checkHome user true "darwin-rebuild";
    assert user.programs.obsidian.enable && user.programs.obsidian.cli.enable;
    assert hasPackage user "obsidian" && !hasPackage user "obsidian-headless";
    assert lib.hasSuffix "/bin/sox" voice.soxBin;
    assert lib.hasSuffix "/bin/whisper-cli" voice.whisperBin;
    assert voice.modelPath != "";
    assert user.programs.ssh.settings."*".data.UseKeychain == "yes";
    assert user.home.file ? ".aerospace.toml";
    assert lib.hasInfix "Catppuccin" user.home.file.".config/ghostty/config".text;
    assert (builtins.fromJSON user.home.file.".config/karabiner/karabiner.json".text).profiles != [ ];
    assert c.nix-homebrew.user == "kacper" && c.homebrew.enable;
    assert lib.hasInfix "aerospace" c.homebrew.extraConfig;
    assert c.system.defaults.dock.autohide;
    assert c.launchd.agents ? spotify;
    assert c.fonts.packages != [ ];
    true;
in
{
  flake.checks = {
    aarch64-darwin.macbook =
      assert checkMac mac.config;
      mac.system;
    aarch64-darwin.mac-tools = mac.pkgs.runCommand "macbook-tools" { } ''
      bin=${mac.config.home-manager.users.kacper.home.path}/bin
      for tool in pi claude docker colima kubectl node asdf ncat yazi scrcpy magick; do
        test -x "$bin/$tool" || { echo "Missing $tool"; exit 1; }
      done
      touch "$out"
    '';
    x86_64-linux = {
      homelab =
        assert checkHome homelab.config false "home-manager switch";
        assert !homelab.config.programs.obsidian.enable;
        assert hasPackage homelab.config "obsidian-headless" && !hasPackage homelab.config "obsidian";
        homelab.activationPackage;
      wsl =
        let
          c = wsl.config;
          user = c.home-manager.users.nixos;
        in
        assert c.wsl.enable && c.wsl.defaultUser == "nixos";
        assert !c.wsl.wslConf.automount.enabled && !c.wsl.wslConf.automount.mountFsTab;
        assert !c.wsl.wslConf.interop.enabled && !c.wsl.wslConf.interop.appendWindowsPath;
        assert !c.wsl.interop.includePath;
        assert c.system.stateVersion == "26.11";
        assert user.home.username == "nixos" && user.home.homeDirectory == "/home/nixos";
        assert checkHome user false "nixos-rebuild switch";
        c.system.build.toplevel;
      # Evaluate a non-development environment without building another closure.
      baseline =
        assert !baseline.config.programs.neovim.enable;
        assert !baseline.config.programs.direnv.enable;
        assert lib.elem linux.vim baseline.config.home.packages;
        assert builtins.isString baseline.activationPackage.drvPath;
        linux.runCommand "baseline-evaluated" { } "touch $out";
      smoke = linux.runCommand "homelab-tools" { } ''
        export HOME="$TMPDIR/home"
        mkdir -p "$HOME"
        generation=${homelab.activationPackage}
        export PATH="$generation/home-path/bin:$PATH"
        for tool in jq fd rg bat glow file gh lazygit uv just age sops gpg aws docker k9s kubectl pi claude nvim git delta zsh atuin starship zoxide direnv ob; do
          test -x "$generation/home-path/bin/$tool" || { echo "Missing $tool"; exit 1; }
        done
        zsh -n "$generation/home-files/.zshrc"
        ${linux.openssh}/bin/ssh -G -T -F "$generation/home-files/.ssh/config" github-perkam > ssh-settings
        grep -q 'id_ed25519_github_perkam' ssh-settings
        grep -q 'addkeystoagent 28800' ssh-settings
        pi --version
        claude --version
        docker --version
        kubectl version --client
        echo 'assert(loadfile("${./features/neovim/init.lua}")); assert(loadfile("${./features/neovim/lua/godot.lua}"))' > check.lua
        nvim --headless -u NONE -i NONE -l check.lua
        touch "$out"
      '';
    };
  };
}

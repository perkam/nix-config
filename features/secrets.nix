# Secrets management via agenix.
#
# Encrypted values live in secrets/*.age and are committed to Git; the
# recipient public keys live in secrets/agenix-rules.nix. Private keys stay
# outside the repository at ~/.config/sops/age/keys.txt on each machine.
#
# Home Manager decrypts each declared secret during activation into a
# per-user runtime directory (mode 0400). Only the decrypted file *path*
# appears in the Nix store, never the value.
#
# To read a secret in a command, inject it only into that process, e.g.:
#   my-cli() {
#     MY_CLI_API_KEY="$(<${config.age.secrets.my-cli-api-key.path})" command my-cli "$@"
#   }
#
# Do not put secret values in Nix options such as home.sessionVariables or
# programs.zsh.sessionVariables: those are written into the world-readable
# Nix store.
{ inputs, ... }:
{
  # Wire the agenix Home Manager module and identity path for both hosts.
  # `age.enable` is derived from declared secrets, so a host with no secrets
  # has no activation unit.
  flake.modules.homeManager.base = { config, ... }: {
    imports = [ inputs.agenix.homeManagerModules.default ];

    # The default identityPaths (~/.ssh/id_ed25519, ~/.ssh/id_rsa) don't match
    # our keys; reuse the age key already referenced by SOPS_AGE_KEY_FILE.
    age.identityPaths = [
      "${config.home.homeDirectory}/.config/sops/age/keys.txt"
    ];

    age.secrets.edenai-api-key = {
      file = ../secrets/edenai-api-key.age;
      # Stable path; symlink to the decrypted runtime copy.
      path = "${config.home.homeDirectory}/.config/agenix/edenai-api-key";
    };

    # pi-edenai reads EDENAI_API_KEY from the environment of the shell that
    # starts Pi (it supports no command/file value). Export it at shell startup
    # from the agenix-decrypted file, only when the file exists. This puts the
    # value into every interactive shell's environment, readable by its child
    # processes; the plaintext still never enters the Nix store.
    programs.zsh.initContent = ''
      if [ -r "${config.age.secrets.edenai-api-key.path}" ]; then
        export EDENAI_API_KEY="$(<"${config.age.secrets.edenai-api-key.path}")"
      fi
    '';
  };
}

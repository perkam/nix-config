# System-wide instructions for Pi

## Declarative system management

This machine is managed through Nix. The configuration repository is
`@NIX_CONFIG_DIR@`.

Before installing dependencies or changing persistent system/user configuration:

1. Read that repository's `AGENTS.md` and the relevant configuration modules,
   regardless of the current working directory.
2. Make changes in the Nix configuration repository, not by modifying generated
   files or installing packages imperatively.
3. Prepare dependency changes for a dedicated commit following the repository's
   instructions. Ask if commit authorization is unclear.
4. Obtain explicit approval before activating a system configuration.

Never run imperative package installation, upgrade, or removal commands such as
`brew install`, `brew upgrade`, `npm install -g`, `pip install`,
`nix profile install`, or `nix-env`. Never pipe downloaded scripts into a shell.
Declarative Homebrew casks in Nix are permitted; direct Homebrew commands are not.
Ask before temporary package environments or model downloads; these must not be
used to bypass this policy. Project-local dependency changes must follow the
project's own documented workflow; ask before installation if it is unclear.

If the Nix repository cannot be read, or the correct workflow is unknown, stop
and ask rather than falling back to an imperative installation.

Manage Pi's persistent instructions, extension deployment, and settings through
the Nix repository and Home Manager. Extension source and tests live separately
in `@PI_HARNESS_DIR@`; read its `AGENTS.md` and edit code there. The deployed
extension is linked to that checkout, so code edits need Pi `/reload`, not a
system rebuild. Do not edit Nix-generated settings or instructions directly.
Never expose or commit Pi credentials or session data.

## Agent commit attribution

Mark every agent-created commit in any repository with author name `bułka`,
preserving the configured author email and committer identity. Use
`git -c author.name='bułka' commit ...` rather than changing persistent Git
identity settings. Do not rewrite existing commits unless explicitly requested.
This attribution rule does not grant permission to commit or push.

# Agent instructions

## System management

This repository is the source of truth for system packages and configuration.
Read `README.md` and the relevant modules before changing configuration.

- Never install, upgrade, or remove packages imperatively (for example with
  `brew install`, `brew upgrade`, `npm install -g`, `pip install`,
  `nix profile install`, or `nix-env`). Do not pipe downloaded scripts into a shell.
- Declare CLI dependencies in Nix. Use `profiles/base.nix` for all machines,
  `profiles/workstation.nix` for development machines, and host modules for
  machine-specific dependencies.
- Homebrew GUI applications may be declared in `modules/darwin/homebrew.nix`;
  do not run Homebrew directly. Existing declarative Homebrew use is intentional.
- Manage persistent user configuration with Home Manager. Pi configuration belongs
  in `modules/home/pi/`, imported by `profiles/workstation.nix`. Extension source
  and tests live in `/Users/kacper/projects/pi-harness`; declare their deployment
  here rather than copying the extension code into this repository.
- Ask before using temporary package environments or downloading model weights or
  other large external artifacts. Never use these to bypass declarative management.
- Never run `rebuild`, `darwin-rebuild switch`, `nixos-rebuild switch`, or another
  activation command without explicit approval. Build/evaluate and report results
  separately from activation.
- Do not silently clean up accidental imperative installations. Report what is
  known to have changed and obtain approval for a cleanup plan.

## Validation

- Inspect `git status --short` before editing. Preserve unrelated work.
- Parse changed Nix files with `nix-instantiate --parse <file>`.
- Where practical, evaluate the affected host configuration or run `nix flake check`.
  Report validation failures and any checks not run. Do not update `flake.lock`
  just to make a check pass.
- New files must be tracked for Git-backed flakes to include them. Ask before
  staging if permission has not been granted; do not activate an incomplete flake.

## Commits

- Mark every agent-created commit with author name `bułka`, preserving the
  configured author email and committer identity. Use a per-command override:
  `git -c author.name='bułka' commit ...`. Do not change global/repository Git
  identity settings or rewrite existing commits unless explicitly requested.
- Prepare package additions and their directly required configuration as a
  dedicated, focused commit, separate from unrelated changes.
- Follow existing subject conventions, such as `package: add <tool>` or
  `feat: <description>` for configuration features.
- Stage only explicit relevant paths, never `git add .` or `git add -A`.
- Review the staged diff and validation results before committing.
- Commit only when explicitly requested or already authorized. If a task needs a
  dedicated commit and authorization is unclear, ask. Do not push without approval.

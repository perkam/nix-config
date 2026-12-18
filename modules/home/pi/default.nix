{ config, lib, pkgs, ... }:
let
  cfg = config.programs.pi-voice;
  # Approved multilingual base model. The fixed hash pins the exact artifact.
  baseModel = pkgs.fetchurl {
    name = "ggml-base.bin";
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.bin";
    hash = "sha256-YO1bw90U7qhWST0zQ0m0BXgt3K8AKNS130CINF+6Lv4=";
  };
  # Metal is enabled by default on Darwin; no separate CoreML weights are needed.
  whisper = pkgs.whisper-cpp.override {
    coreMLSupport = false;
    withSDL = false;
  };
in
{
  options.programs.pi-voice = {
    enable = lib.mkEnableOption "local push-to-talk dictation in Pi" // {
      default = pkgs.stdenv.hostPlatform.isDarwin;
    };
    sourceDir = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/projects/pi-harness";
      description = "Local pi-harness checkout. Extension code is linked for development; edits take effect with Pi /reload.";
    };
    modelPath = lib.mkOption {
      type = lib.types.str;
      default = "${baseModel}";
      description = "Local whisper.cpp GGML model. Defaults to the fixed-hash Nix-managed multilingual base model (142 MiB). The extension never downloads weights.";
    };
    language = lib.mkOption {
      type = lib.types.str;
      default = "auto";
      description = "Whisper language code, or auto for detection.";
    };
    holdMs = lib.mkOption { type = lib.types.ints.between 100 2000; default = 250; };
    maxSeconds = lib.mkOption { type = lib.types.ints.between 1 300; default = 60; };
    transcriptionTimeoutSeconds = lib.mkOption { type = lib.types.ints.between 1 600; default = 120; };
  };

  config = lib.mkMerge [
    {
      # Keep Pi's global instructions declarative; applies in every working directory.
      home.file.".pi/agent/AGENTS.md".text = builtins.replaceStrings
        [ "@NIX_CONFIG_DIR@" "@PI_HARNESS_DIR@" ]
        [ "${config.home.homeDirectory}/projects/nix-config" cfg.sourceDir ]
        (builtins.readFile ./AGENTS.md);
    }
    (lib.mkIf cfg.enable {
      home.packages = [ pkgs.sox whisper ];
      # Keep extension code in its own repository; no system rebuild for code edits.
      home.file.".pi/agent/extensions/voice".source =
        config.lib.file.mkOutOfStoreSymlink "${cfg.sourceDir}/extensions/voice";
      home.file.".pi/agent/voice.json".text = builtins.toJSON {
        soxBin = "${pkgs.sox}/bin/sox";
        whisperBin = "${whisper}/bin/whisper-cli";
        inherit (cfg) modelPath language holdMs maxSeconds transcriptionTimeoutSeconds;
      };
    })
  ];
}

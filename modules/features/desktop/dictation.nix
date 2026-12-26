_: {
  flake.modules.homeManager.default = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption mkOption types;
    cfg = config.graphical.dictation;
  in {
    options.graphical.dictation = {
      enable = mkEnableOption "push-to-talk dictation with voxtype";

      model = mkOption {
        type = types.str;
        # multilingual, never use the *.en models, they can't do spanish
        default = "large-v3-turbo";
        description = "whisper model voxtype downloads and transcribes with";
      };

      languages = mkOption {
        type = types.listOf types.str;
        # constrained auto detection, more reliable than "auto" on short clips
        default = ["es" "en"];
        description = "languages whisper picks from on each recording";
      };
    };

    config = mkIf cfg.enable {
      services.voxtype = {
        enable = true;
        # vulkan runs on both the nvidia card and the intel igpu, and it's in the binary cache
        package = pkgs.voxtype-vulkan;
        loadModels = [cfg.model];

        settings = {
          whisper = {
            inherit (cfg) model;
            language = cfg.languages;
          };

          output = {
            # wtype sends unicode through its own keymap, so ñ, á and ¿ don't depend on the layout
            mode = "type";
            fallback_to_clipboard = true;
          };
        };
      };

      # hold SUPER+V to record, release to transcribe and type at the cursor
      wayland.windowManager.hyprland.extraLuaFiles."45-dictation".content = mkIf config.graphical.desktops.hyprland.enable ''
        hl.bind(mod .. " + V", hl.dsp.exec_cmd("voxtype record start"))
        hl.bind(mod .. " + V", hl.dsp.exec_cmd("voxtype record stop"), { release = true })
      '';
    };
  };
}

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
      enable = mkEnableOption "dictation with voxtype";

      streaming = mkOption {
        type = types.bool;
        default = true;
        description = "type the words while speaking instead of all at once when the recording stops";
      };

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
      # the first recording after login failed to open alsa's default (pipewire) device
      systemd.user.services.voxtype.Unit = {
        After = ["pipewire.service" "pipewire-pulse.service"];
        Wants = ["pipewire.service"];
      };

      services.voxtype = {
        enable = true;
        # vulkan runs on both the nvidia card and the intel igpu, and it's in the binary cache
        package = pkgs.voxtype-vulkan;
        loadModels = [cfg.model];

        settings = {
          hotkey = {
            # hyprland binds drive it, the evdev hotkey would read every keyboard through the input group
            enabled = false;
            # live typing needs toggle, holding the keys would turn every typed letter into a SUPER shortcut
            mode =
              if cfg.streaming
              then "toggle"
              else "push_to_talk";
          };

          # the gtk4 osd isn't packaged and the quickshell one needs its qml files
          osd.enabled = false;

          whisper = {
            inherit (cfg) model;
            language = cfg.languages;
            inherit (cfg) streaming;
          };

          output = {
            # wtype sends unicode through its own keymap, so ñ, á and ¿ don't depend on the layout
            mode = "type";
            fallback_to_clipboard = true;
          };
        };
      };

      # streaming: SUPER+V starts and stops. otherwise hold SUPER+V to record, release to transcribe
      wayland.windowManager.hyprland.extraLuaFiles."45-dictation".content = mkIf config.graphical.desktops.hyprland.enable (
        if cfg.streaming
        then ''
          hl.bind(mod .. " + V", hl.dsp.exec_cmd("voxtype record toggle"))
        ''
        else ''
          hl.bind(mod .. " + V", hl.dsp.exec_cmd("voxtype record start"))
          hl.bind(mod .. " + V", hl.dsp.exec_cmd("voxtype record stop"), { release = true })
        ''
      );
    };
  };
}

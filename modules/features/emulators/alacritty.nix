{self, ...}: {
  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: let
    cfg = config.graphical.emulators;
  in {
    options.graphical.emulators.alacritty = {
      enable = self.lib.mkProgramEnableOption cfg "alacritty";

      desktopId = lib.mkOption {
        type = lib.types.str;
        default = "Alacritty.desktop";
        description = "desktop entry id of alacritty";
      };
    };

    config = lib.mkIf cfg.alacritty.enable {
      programs.alacritty = {
        enable = true;

        settings = {
          colors = {
            primary = {
              background = "#0A0A0A";
              foreground = "#bdb9ae";
            };

            normal = {
              black = "#15171c";
              red = "#ec5f67";
              green = "#80a763";
              yellow = "#fdc253";
              blue = "#5485c0";
              magenta = "#bf83c0";
              cyan = "#57c2c0";
              white = "#eeece7";
            };

            bright = {
              black = "#545454";
              red = "#ff6973";
              green = "#93d393";
              yellow = "#ffd156";
              blue = "#4d83d0";
              magenta = "#ff55ff";
              cyan = "#83e8e4";
              white = "#ffffff";
            };
          };

          cursor = {
            blink_interval = 5;
            thickness = 0.2;
            unfocused_hollow = true;
          };

          font = let
            family = cfg.font.family;
            size = cfg.font.size * 1.0;
          in {
            inherit size;

            normal = {
              inherit family;
              style = "Regular";
            };

            bold = {
              inherit family;
              style = "Bold";
            };

            italic = {
              inherit family;
              style = "Italic";
            };

            bold_italic = {
              inherit family;
              style = "Bold Italic";
            };

            offset = {
              x = 0;
              y = 0;
            };
          };

          window = {
            padding = {
              x = 12;
              y = 5;
            };
            opacity = 0.9;
            dynamic_title = true;
          };
        };
      };

      xdg.terminal-exec = {
        enable = true;
        settings.default = lib.mkOrder (self.lib.terminalExecPriority cfg "alacritty") ["Alacritty.desktop"];
      };
    };
  };
}

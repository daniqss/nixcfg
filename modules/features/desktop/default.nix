{self, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    ...
  }: let
    vec2 = lib.types.submodule {
      options = {
        x = lib.mkOption {
          type = lib.types.int;
          description = "x component";
          default = 0;
        };
        y = lib.mkOption {
          type = lib.types.int;
          description = "y component";
          default = 0;
        };
      };
    };
  in {
    options.graphical.desktops =
      self.lib.mkProgramGroupOptions {
        description = "which desktop to use";
        packages = [pkgs.hyprland];
        default = pkgs.hyprland;
      }
      // {
        layouts = lib.mkOption {
          type = lib.types.listOf (lib.types.enum ["us" "es"]);
          default = ["us" "es"];
          description = "keyboard layouts";
        };

        variants = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = {
            # altgr-intl deja el teclado americano intacto y pone los acentos en
            # AltGr: AltGr+n = ñ, AltGr+' y vocal = á, AltGr+" y vocal = ü
            us = "altgr-intl";
            es = "";
          };
          description = "xkb variant to use for each keyboard layout";
        };

        layoutsToDesktopConfig = lib.mkOption {
          type = lib.types.unspecified;
          description = "generate layout config from options";
        };

        variantsToDesktopConfig = lib.mkOption {
          type = lib.types.unspecified;
          description = "generate variant config from options";
        };

        monitorToDesktopConfig = lib.mkOption {
          type = lib.types.unspecified;
          description = "generate the config for the desktop from the monitors option";
        };

        workspacesOnCurrentMonitor = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            Qtile like workspaces. Bring the requested workspace to the focused monitor,
              swapping it with the other monitor if it is already visible there
          '';
        };

        touchpadSensitivity = lib.mkOption {
          type = lib.types.numbers.between (-1.0) 1.0;
          default = 0.1;
          description = ''
            libinput accel speed applied to every touchpad, -1.0 to 1.0
          '';
        };

        # shared by the desktop and the shell so the bar's corners line up with the windows
        windows = {
          gaps = lib.mkOption {
            type = lib.types.ints.unsigned;
            default = 3;
            description = "gap between the windows and to the monitor edges";
          };

          border = lib.mkOption {
            type = lib.types.ints.unsigned;
            default = 2;
            description = "window border width";
          };

          rounding = lib.mkOption {
            type = lib.types.ints.unsigned;
            default = 10;
            description = "window corner radius";
          };
        };

        monitors = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              name = lib.mkOption {
                type = lib.types.str;
                description = "name of the monitor";
              };

              resolution = lib.mkOption {
                type = lib.types.nullOr vec2;
                default = null;
                description = "monitor resolution, null uses the highest one the monitor supports";
              };

              refresh = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "refresh rate, null uses the highest one the monitor supports at the chosen resolution. Needs resolution to be set";
              };

              position = lib.mkOption {
                type = vec2;
                description = "position of the monitor";
              };

              scale = lib.mkOption {
                type = lib.types.float;
                default = 1.0;
                description = "scale of the monitor";
              };

              mirror = lib.mkOption {
                type = lib.types.str;
                default = "";
                description = "name of the monitor to mirror";
              };

              vrr = lib.mkOption {
                type = lib.types.nullOr (lib.types.enum [0 1 2 3]);
                default = null;
                description = "variable refresh rate, 0 off, 1 always, 2 fullscreen only, 3 fullscreen with game or video content";
              };
            };
          });
        };
      };
  };
}

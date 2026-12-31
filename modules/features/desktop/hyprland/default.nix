{inputs, ...}: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    inherit (pkgs.stdenv.hostPlatform) system;
    hyprland = inputs.hyprland.packages.${system};
    hyprlandPkgs = inputs.nixpkgs-hyprland.legacyPackages.${system};
    users = config.nixcfg.users |> lib.attrNames |> map (name: config.home-manager.users.${name});
  in {
    config = lib.mkIf (lib.any (user: user.graphical.enable) users) {
      environment.variables.NIXOS_OZONE_WL = "1";

      # hyprlock falls back to /etc/pam.d/su without its own pam service
      security.pam.services.hyprlock = {};

      programs.hyprland = {
        enable = true;
        package = hyprland.hyprland;
        portalPackage = hyprland.xdg-desktop-portal-hyprland;
      };

      # hyprland links the mesa of its own nixpkgs, a different system one costs fps
      hardware.graphics = {
        package = hyprlandPkgs.mesa;
        package32 = hyprlandPkgs.pkgsi686Linux.mesa;
      };

      xdg.portal = {
        enable = true;
        config.hyprland = {
          default = ["hyprland"];
          "org.freedesktop.impl.portal.FileChooser" = ["gnome"];
        };
        extraPortals = with pkgs; [
          xdg-desktop-portal-gnome
        ];
      };
    };
  };

  flake.modules.homeManager.default = {lib, ...}: let
    inherit (lib) mkOption types;

    vec2 = types.submodule {
      options = {
        x = mkOption {
          type = types.int;
          default = 0;
        };
        y = mkOption {
          type = types.int;
          default = 0;
        };
      };
    };
  in {
    options.graphical.hyprland = {
      layouts = mkOption {
        type = types.listOf (types.enum ["us" "es"]);
        default = ["us" "es"];
        description = "keyboard layouts";
      };

      workspacesOnCurrentMonitor = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Qtile like workspaces. Bring the requested workspace to the focused monitor,
            swapping it with the other monitor if it is already visible there
        '';
      };

      # shared with mandra so the bar's corners line up with the windows
      windows = {
        gaps = mkOption {
          type = types.ints.unsigned;
          default = 3;
        };

        border = mkOption {
          type = types.ints.unsigned;
          default = 2;
        };

        rounding = mkOption {
          type = types.ints.unsigned;
          default = 10;
        };
      };

      monitors = mkOption {
        type = types.listOf (types.submodule {
          options = {
            name = mkOption {type = types.str;};

            resolution = mkOption {
              type = types.nullOr vec2;
              default = null;
              description = "null uses the highest one the monitor supports";
            };

            refresh = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "null uses the monitor's preferred mode at the chosen resolution (often 60 Hz, not the highest). Needs resolution to be set";
            };

            position = mkOption {type = vec2;};

            scale = mkOption {
              type = types.float;
              default = 1.0;
            };

            mirror = mkOption {
              type = types.str;
              default = "";
              description = "name of the monitor to mirror";
            };

            vrr = mkOption {
              type = types.nullOr (types.enum ["off" "always" "fullscreen" "fullscreen-content"]);
              default = "fullscreen";
              description = ''
                variable refresh rate (freesync):
                  - off: disabled
                  - always: enabled everywhere
                  - fullscreen: enabled only for fullscreen windows
                  - fullscreen-content: enabled only for fullscreen games or video
                ignored by monitors that do not support it, null leaves it to hyprland's misc.vrr
              '';
            };
          };
        });
      };
    };
  };
}

_: let
  emulators = ["ghostty" "alacritty"];
in {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    cfg = config.graphical.emulators;
  in {
    options.graphical.emulators = {
      enable = lib.mkEnableOption "the default program of the group";

      default = lib.mkOption {
        type = lib.types.package;
        default = pkgs.ghostty;
        description = "available terminal emulators, one of ${toString emulators}";
      };

      font = {
        family = lib.mkOption {
          type = lib.types.str;
          default = "CaskaydiaCove Nerd Font Mono";
          description = "font family";
        };

        size = lib.mkOption {
          type = lib.types.ints.positive;
          default = 13;
          description = "font size";
        };
      };
    };

    config.assertions = [
      {
        # compared by name so overridden packages are still accepted
        assertion = lib.elem (lib.getName cfg.default) emulators;
        message = "graphical.emulators.default must be one of ${toString emulators}, got ${lib.getName cfg.default}";
      }
    ];
  };
}

_: {
  flake.modules.nixos.default = {
    lib,
    pkgs,
    config,
    ...
  }: let
    cfg = config.common.boot;

    inherit (config.theme.colors) terminal;

    # limine wants the hex colors without the leading #
    hex = lib.removePrefix "#";
    ansi = colors:
      with colors;
        [black red green yellow blue magenta cyan white]
        |> map hex
        |> lib.concatStringsSep ";";
  in {
    options.common.boot = {
      enable = lib.mkEnableOption "limine as the EFI bootloader" // {default = true;};

      maxGenerations = lib.mkOption {
        type = lib.types.int;
        default = 5;
        description = "maximum number of generations shown in the limine menu";
      };

      # needs sbctl keys in /var/lib/sbctl already enrolled in the firmware
      secureBoot.enable = lib.mkEnableOption "secure boot, signing limine with sbctl";

      windows.enable = lib.mkEnableOption "a limine entry chainloading windows from the same ESP";
    };

    config = lib.mkIf cfg.enable {
      boot.loader.efi.canTouchEfiVariables = true;

      boot.loader.limine = {
        enable = true;
        inherit (cfg) maxGenerations;

        secureBoot = {
          inherit (cfg.secureBoot) enable;
        };

        extraEntries = lib.mkIf cfg.windows.enable ''
          /Windows
            protocol: efi
            path: boot():/EFI/Microsoft/Boot/bootmgfw.efi
        '';

        style = {
          wallpapers = [];

          interface = {
            brandingColor = hex terminal.accent;
            helpColor = hex terminal.accent;
            helpColorBright = hex terminal.accent;
          };

          graphicalTerminal = {
            palette = ansi terminal.normal;
            brightPalette = ansi terminal.bright;
            background = hex terminal.background;
            foreground = hex terminal.foreground;
            brightBackground = hex terminal.bright.black;
            brightForeground = hex terminal.bright.white;
          };
        };
      };

      environment.systemPackages = lib.mkIf cfg.secureBoot.enable [pkgs.sbctl];
    };
  };
}

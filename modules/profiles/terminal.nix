_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkDefault mkIf;
    cfg = config.terminal;
  in {
    options.terminal.enable = lib.mkEnableOption "Enable some terminal stuff";

    config = mkIf cfg.enable {
      terminal.shell.enable = mkDefault true;
      terminal.rom.enable = mkDefault true;

      home.packages = with pkgs; [
        bat
        eza
        killall
        fastfetch
        bottom
        htop
        cava

        micro

        zip
        unzip

        timg
      ];
    };
  };
}

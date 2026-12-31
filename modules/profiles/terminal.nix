_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf;
    cfg = config.terminal;
  in {
    options.terminal.enable = lib.mkEnableOption "Enable some terminal stuff";

    config = mkIf cfg.enable {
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

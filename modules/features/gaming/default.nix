_: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: {
    options.desktop.gaming.enable = lib.mkEnableOption "enable gaming";

    config = lib.mkIf config.desktop.gaming.enable {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };
    };
  };

  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption mkDefault;
  in {
    options.graphical.gaming.enable = mkEnableOption "enable gaming packages session";

    config = mkIf config.graphical.gaming.enable {
      graphical.gaming = {
        minecraft.enable = mkDefault true;
        hollowknight.enable = mkDefault false;
      };

      home.packages = with pkgs; [
        # tetris clon
        apotris
      ];
    };
  };
}

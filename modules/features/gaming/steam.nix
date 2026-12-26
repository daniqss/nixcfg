_: {
  flake.modules.nixos.default = {
    config,
    lib,
    pkgs,
    ...
  }: {
    options.desktop.gaming.steam.enable = lib.mkEnableOption "enable steam";

    config = lib.mkIf config.desktop.gaming.steam.enable {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;

        protontricks.enable = true;

        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
      };
    };
  };
}

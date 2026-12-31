_: {
  flake.modules.homeManager.default = {
    config,
    pkgs,
    lib,
    ...
  }: {
    options.graphical.browsers.enable = lib.mkEnableOption "browsers";

    config = lib.mkIf (config.graphical.browsers.enable && !config.platform.isNixOS) {
      home.packages = [pkgs.firefox];
    };
  };
}

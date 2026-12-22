_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption mkMerge;
    cfg = config.graphical.misc;
  in {
    options.graphical.misc.enable = mkEnableOption "enable misc packages";
    options.graphical.misc.personal.enable = mkEnableOption "enable misc packages";
    options.graphical.misc.work.enable = mkEnableOption "enable misc packages";

    config = lib.mkIf cfg.enable {
      home.packages = mkMerge [
        # common
        (with pkgs; [
          gnome-calculator
          gnome-disk-utility

          pwvucontrol

          nautilus
          nautilus-open-any-terminal

          libreoffice

          alsa-utils
          playerctl
          brightnessctl
          cliphist
          wl-clipboard

          spotify
          # spotifast
        ])

        (mkIf cfg.personal.enable (with pkgs; [
          (discord.override {withVencord = true;})
          dirlock
          qbittorrent
          obsidian
          loupe
        ]))

        (mkIf cfg.work.enable (with pkgs; [
          iio-oscilloscope
          tio
          slack
          inspectrum
        ]))
      ];
    };
  };
}

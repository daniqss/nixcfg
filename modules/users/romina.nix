_: {
  flake.modules.homeManager.romina = {pkgs, ...}: {
    graphical.emulators.enable = true;

    fonts.fontconfig.enable = true;

    home = {
      stateVersion = "26.11";

      packages = with pkgs; [
        google-chrome
        calibre
        kdePackages.kmines
        libreoffice-qt
        hunspellDicts.es_ES
        vlc

        # ghostty's font
        nerd-fonts.caskaydia-cove
      ];
    };
  };
}

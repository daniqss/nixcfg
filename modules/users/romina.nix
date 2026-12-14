_: {
  flake.modules.homeManager.romina = {pkgs, ...}: {
    graphical.emulators.enable = true;

    fonts.fontconfig.enable = true;

    home = {
      stateVersion = "26.11";

      sessionVariables = {
        XDG_DESKTOP_DIR = "$HOME";
        XDG_DOCUMENTS_DIR = "$HOME/Documents";
        XDG_DOWNLOAD_DIR = "$HOME/Downloads";
        XDG_PICTURES_DIR = "$HOME/Pictures";
        XDG_VIDEOS_DIR = "$HOME/Videos";
      };

      packages = with pkgs; [
        google-chrome
        calibre
        kdePackages.kmines
        libreoffice-qt
        hunspellDicts.es_ES
        vlc
        qbittorrent
        keepassxc
        system-config-printer
        unzip
        p7zip

        nerd-fonts.caskaydia-cove
      ];
    };
  };
}

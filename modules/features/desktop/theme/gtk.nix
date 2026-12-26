_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    config = lib.mkIf config.graphical.enable {
      # the recolored folders inherit the rest from morewaita and adwaita
      home.packages = config.theme.icons.inherited ++ [pkgs.adwaita-colors];

      home.pointerCursor = {
        enable = true;

        gtk.enable = true;
        x11.enable = true;
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };

      # imported by gtk.css below, apps read it at startup
      xdg.configFile = lib.genAttrs ["gtk-3.0/colors.css" "gtk-4.0/colors.css"] (_: {
        source = "${config.theme.generated}/gtk-colors.css";
        force = true;
      });

      dconf.settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };

      gtk = {
        enable = true;

        iconTheme = {
          inherit (config.theme.icons) name package;
        };

        gtk2.extraConfig = ''
          gtk-xft-antialias=1
          gtk-xft-hinting=1
          gtk-xft-hintstyle="hintslight"
          gtk-xft-rgba="rgb"
        '';

        gtk3 = {
          theme = {
            package = pkgs.adw-gtk3;
            name = "adw-gtk3-dark";
          };
          extraConfig = {
            gtk-application-prefer-dark-theme = 1;
            gtk-xft-antialias = 1;
            gtk-xft-hinting = 1;
            gtk-xft-hintstyle = "hintslight";
            gtk-xft-rgba = "rgb";
            gtk-decoration-layout = "menu:";
          };
          extraCss = "@import 'colors.css';";
        };

        gtk4 = {
          theme.name = "Adwaita-dark";
          extraConfig.gtk-decoration-layout = "menu:";

          extraCss = "@import 'colors.css';";
        };
      };
    };
  };
}

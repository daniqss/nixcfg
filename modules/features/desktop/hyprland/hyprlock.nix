{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    hyprlandPkgs = inputs.nixpkgs-hyprland.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    config = lib.mkIf config.graphical.enable {
      programs.hyprlock = {
        enable = true;

        # pam mismatch in foreign distros
        package =
          if config.platform.isNixOS
          then hyprlandPkgs.hyprlock
          else null;

        settings = {
          background = {
            monitor = "";
            path = "${config.theme.wallpaper}";
            blur_passes = 1;
            contrast = 0.8916;
            brightness = 0.8172;
            vibrancy = 0.1696;
            vibrancy_darkness = 0.0;
          };

          general = {
            hide_cursor = true;
          };

          input-field = {
            monitor = "";
            size = "250, 60";
            outline_thickness = 2;
            dots_size = 0.2;
            dots_spacing = 0.2;
            dots_center = true;
            outer_color = "rgba(0, 0, 0, 0)";
            inner_color = "rgba(0, 0, 0, 0.5)";
            font_color = "rgb(200, 200, 200)";
            fade_on_empty = false;
            placeholder_text = ''<i><span foreground="##cdd6f4">Type to Unlock!</span></i>'';
            hide_input = false;
            position = "0, -120";
            halign = "center";
            valign = "center";
          };

          label = [
            # TIME
            {
              monitor = "";
              text = ''cmd[update:1000] echo "<span font_weight='ultrabold'>$(date +"%-I:%M%p")</span>"'';
              color = "rgba(255, 255, 255, 0.6)";
              font_size = 120;
              font_family = "JetBrainsMono Nerd Font Mono";
              position = "0, -300";
              halign = "center";
              valign = "top";
            }

            # USER
            {
              monitor = "";
              text = "Hi there, $USER";
              color = "rgba(255, 255, 255, 0.6)";
              font_size = 25;
              font_family = "JetBrainsMono Nerd Font Mono";
              position = "0, -40";
              halign = "center";
              valign = "center";
            }

            # # CURRENT SONG
            # {
            #   monitor = "";
            #   text = ''cmd[update:1000] echo "$(~/.config/scripts/what_song.sh)"'';
            #   color = "rgba(255, 255, 255, 0.6)";
            #   font_size = 18;
            #   font_family = "JetBrainsMono, Font Awesome 6 Free Solid";
            #   position = "0, 5";
            #   halign = "center";
            #   valign = "bottom";
            # }

            # DATE
            {
              monitor = "";
              text = ''cmd[update:1000] echo "<span font_weight='ultrabold'>$(date +'%d %b,%A')</span>"'';
              color = "rgba(255, 255, 255, 0.6)";
              font_size = 15;
              font_family = "JetBrainsMono Nerd Font Mono";
              position = "0, -10";
              halign = "center";
              valign = "top";
            }
          ];
        };
      };
    };
  };
}

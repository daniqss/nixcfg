_: {
  graphical = {
    enable = true;
    dictation.enable = false;

    desktops = {
      layouts = ["us" "es"];

      monitors = [
        {
          name = "eDP-1";
          resolution = {
            x = 1920;
            y = 1080;
          };
          position = {
            x = 0;
            y = 0;
          };
        }
        {
          name = "HDMI-A-1";
          resolution = {
            x = 1920;
            y = 1080;
          };
          position = {
            x = 0;
            y = 0;
          };
          mirror = "eDP-1";
        }
      ];
    };

    gaming = {
      enable = true;

      minecraft.instances.ferreiros = {
        enable = true;

        # cheaper settings, the laptop can't take the desktop ones
        shaders = false;

        options = {
          "key_key.hotbar.1" = "key.keyboard.1";
          "key_key.hotbar.2" = "key.keyboard.2";
          renderDistance = 10;
          simulationDistance = 8;

          # decreased
          particles = 1;
        };
      };
    };
  };

  dev.enable = true;
  terminal.enable = true;
}

{pkgs, ...}: {
  graphical = {
    enable = true;
    dictation.enable = true;

    gaming = {
      enable = true;
      hollowknight.enable = true;
      minecraft.instances.ferreiros.enable = true;
    };
    emulators.font.size = 12;

    desktops = {
      monitors = [
        {
          name = "DP-2";
          resolution = {
            x = 1920;
            y = 1080;
          };
          refresh = "143.85";
          position = {
            x = 0;
            y = 0;
          };
        }
        # {
        #   name = "HDMI-A-1";
        #   resolution = {
        #     x = 1920;
        #     y = 1080;
        #   };
        #   refresh = "60.0";
        #   position = {
        #     x = 1920;
        #     y = 0;
        #   };
        # }
      ];
    };
  };
  dev.enable = true;
  terminal = {
    enable = true;
    shell.default = pkgs.zsh;
  };
}

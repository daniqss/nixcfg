{lib, ...}: {
  terminal = {
    enable = true;
    zsh.enable = true;
    nushell.enable = false;

    git = {
      email = "daniel.queijo@alen.space";
      personal.enable = true;
      forges = [
        {
          host = "gitlab.alen.space";
          identityFile = "~/.ssh/gitlab_ed25519";
        }
      ];
    };

    ssh = {
      homelab.enable = false;

      hosts.minipc-totem = {
        hostname = "10.1.0.158";
        user = "alen";
        identityFile = "~/.ssh/minipc_totem_ed25519";
      };
    };
  };

  dev = {
    enable = true;
    # editors.emacs.enable = false;
    # editors.nvim.enable = false;
  };

  graphical = {
    enable = true;

    browsers.enable = true;

    hyprland = {
      workspacesOnCurrentMonitor = true;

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
            x = 1920;
            y = 0;
          };
        }
      ];
    };

    misc = {
      personal.enable = lib.mkForce false;
      work.enable = lib.mkForce true;
    };

    gaming.enable = false;
  };

  programs.ghostty.settings.font-size = 12;
}

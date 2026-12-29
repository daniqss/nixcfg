{
  config,
  pkgs,
  ...
}: {
  config = {
    theme.wallpaper = ../../../assets/wallpapers/rhythmofwar-wallpaper-1920x1080.jpg;
    common = {
      boot = {
        secureBoot.enable = true;
        windows.enable = true;
      };

      tailscale = {
        enable = true;
        role = "client";
      };

      binfmt = {
        enable = true;
        emulatedSystems = ["armv6l-linux" "aarch64-linux"];
      };

      syncthing.enable = false;
      ssh.enable = true;
    };

    desktop = {
      enable = true;
      gaming.enable = true;

      lavd.enable = config.desktop.gaming.enable;
      bench.enable = true;

      vm = {
        podman.enable = true;
        libvirt.enable = true;

        virtualbox = {
          enable = false;
          guest.enable = false;
        };
      };
    };

    server.enable = false;

    # nvidia config
    services.xserver.videoDrivers = ["nvidia"];
    hardware.nvidia = {
      open = true;
      modesetting.enable = true;
      powerManagement.enable = true;
    };
    boot.initrd.kernelModules = ["nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm"];

    boot.kernelPackages = pkgs.linuxPackages_latest;

    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    system.stateVersion = config.system.nixos.release;
  };
}

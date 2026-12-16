{
  config,
  pkgs,
  lib,
  ...
}: {
  config = {
    common = {
      # uses the raspberry-pi bootloader from nixos-raspberrypi
      boot.enable = lib.mkForce false;

      tailscale = {
        enable = true;
        role = "both";
      };
      syncthing.enable = false;
      binfmt.enable = false;
      gpg.enable = false;
      dns.server.enable = true;

      ssh = {
        enable = true;
        permitRootLogin = "yes";
      };
    };
    server = {
      enable = true;
      immich = {
        enable = true;
        # experimental: immich ml on the videocore vii through webgpu -> dawn -> vulkan (v3dv)
        ml.webgpu = {
          enable = true;
          vulkanIcd = "/run/opengl-driver/share/vulkan/icd.d/broadcom_icd.aarch64.json";
        };
      };
      forgejo.enable = true;

      # tailscale ip, the other machines resolve <service>.bondsmith.tailb76493.ts.net to it
      caddy.address = "100.77.11.37";
      minecraft.enable = true;

      # TODO: remove once containers-migrate has moved the databases into the containers,
      # see modules/features/services/postgresql.nix
      postgresql.enable = true;
    };
    desktop.enable = false;

    boot.kernelParams = [
      "nvme.max_host_mem_size_mb=128"
      "nvme_core.default_ps_max_latency_us=0"
      "pcie_aspm=off"
    ];

    hardware.graphics = {
      enable = true;
      extraPackages = with pkgs; [mesa];
    };

    networking.networkmanager.enable = true;
    system.stateVersion = config.system.nixos.release;
  };
}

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
      immich.enable = true;
      forgejo.enable = true;

      # tailscale ip, the other machines resolve <service>.bondsmith.tailb76493.ts.net to it
      caddy.address = "100.77.11.37";
      minecraft.instances.ferreiros.enable = true;

      rex = {
        enable = true;
        principals = ["tailscale:danielqueijo14@gmail.com"];
      };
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

_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    port = 2283;
    mediaLocation = "/var/lib/immich";
  in {
    options.server.immich.enable = lib.mkEnableOption "enable Immich server";

    config = lib.mkIf config.server.immich.enable {
      environment.systemPackages = [
        pkgs.immich-cli
        (pkgs.writeShellScriptBin "immich-admin" ''
          exec sudo ${lib.getExe' pkgs.nixos-container "nixos-container"} run immich -- \
            runuser -u immich -- ${lib.getExe' pkgs.immich "immich-admin"} "$@"
        '')
      ];

      # immich with its own postgresql (vectorchord) and redis, see containers.nix
      server.containers.instances.immich = {
        id = 1;
        persist = [mediaLocation];

        # photos.<domain> needs the caddy root ca on the other hosts, see caddy.nix
        # the phone can't resolve nor trust photos.<domain>,
        # so the immich app uses the bare domain with the tailscale certificate
        ingress.photos = {
          inherit port;
          root = true;
        };

        # server, machine learning, postgresql and redis on a 4 GB pi, the background jobs
        # (thumbnails, ml) shouldn't starve minecraft nor the host
        memoryMax = "2G";
        memoryHigh = "1536M";
        cpuWeight = 50;
        cpuQuota = "300%";

        config = {
          services.immich = {
            enable = true;
            host = "0.0.0.0";
            inherit port mediaLocation;
            openFirewall = true;
          };

          # the models take most of the memory, past this they get pushed to swap
          # rather than the whole container being oom killed
          systemd.services.immich-machine-learning.serviceConfig = {
            MemoryHigh = "1G";
            MemoryMax = "1536M";
            CPUWeight = 20;
          };

          # the ids immich already had on the host (bondsmith), owners of the bind mounted data,
          # so the data needs no chown
          users.users.immich.uid = 994;
          users.groups.immich.gid = 989;
        };
      };
    };
  };
}

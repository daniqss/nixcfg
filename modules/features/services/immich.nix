_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    container = config.server.containers.instances.immich;
    port = 2283;
    mediaLocation = "/var/lib/immich";

    # the ids immich already had on the host (bondsmith), owners of the bind mounted data,
    # so the data needs no chown
    uid = 994;
    gid = 989;
  in {
    options.server.immich.enable = lib.mkEnableOption "enable Immich server";

    config = lib.mkIf config.server.immich.enable {
      environment.systemPackages = [
        pkgs.immich-cli
        (pkgs.writeShellScriptBin "immich-admin" ''
          exec sudo ${lib.getExe' pkgs.nixos-container "nixos-container"} run immich -- \
            runuser -u immich -- immich-admin "$@"
        '')
      ];

      # photos.<domain> needs the caddy root ca on the other hosts, see caddy.nix
      server.caddy = let
        upstream = "http://${container.localAddress}:${toString port}";
      in {
        proxies.photos = {inherit upstream;};

        # the phone can't resolve nor trust photos.<domain>,
        # so the immich app uses the bare domain with the tailscale certificate
        root = lib.mkDefault upstream;
      };

      # immich with its own postgresql (vectorchord) and redis, see containers.nix
      server.containers.instances.immich = {
        id = 1;
        persist = [mediaLocation];

        # server, machine learning, postgresql and redis on a 4 GB pi, the background jobs
        # (thumbnails, ml) shouldn't starve minecraft nor the host
        memoryMax = "2G";
        memoryHigh = "1536M";
        cpuWeight = 50;
        cpuQuota = "300%";

        config = {
          environment.systemPackages = [pkgs.immich];

          services.immich = {
            enable = true;
            package = pkgs.immich;
            host = "0.0.0.0";
            inherit port mediaLocation;
            openFirewall = true;

            accelerationDevices = null;
          };

          # the models take most of the memory, past this they get pushed to swap
          # rather than the whole container being oom killed
          systemd.services.immich-machine-learning.serviceConfig = {
            MemoryHigh = "1G";
            MemoryMax = "1536M";
            CPUWeight = 20;
          };

          users.users.immich.uid = uid;
          users.groups.immich = {inherit gid;};
        };
      };
    };
  };
}

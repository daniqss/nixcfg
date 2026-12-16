# declarative nixos containers (systemd-nspawn) for the server services
#
# every service gets its own container with its own dependencies (postgresql, redis...),
# so e.g. immich's postgres with vectorchord never shares a cluster with forgejo's
#
# networking: each container has a private veth pair
#   host      10.233.<id>.1  (ve-<name>)
#   container 10.233.<id>.2  (eth0)
# caddy on the host reaches the containers at their local address, the containers reach
# the internet through nat, and forwardPorts exposes extra ports on the host addresses
#
# useful commands
#   sudo nixos-container root-login <name>
#   sudo nixos-container run <name> -- <cmd>
#   systemctl status container@<name>
#   journalctl -M <name> -u <unit>
_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    cfg = config.server.containers;
    hostConfig = config;

    # bind mounts of a container, container path to host path
    mounts = name: c:
      lib.genAttrs c.persist (path: path)
      // lib.optionalAttrs config.containers.${name}.config.services.postgresql.enable {
        "/var/backup/postgresql" = "/var/backup/postgresql/${name}";
      };

    # shared by every container
    common = {config, ...}: {
      # reuse the host pkgs, faster evaluation and same overlays
      nixpkgs.pkgs = pkgs;
      system.stateVersion = hostConfig.system.stateVersion;

      # the host resolv.conf points to magicdns, unreachable from the private network
      networking.useHostResolvConf = false;
      networking.nameservers = cfg.nameservers;

      # same terminals as the host, for consoles attached with machinectl shell
      environment.enableAllTerminfo = hostConfig.environment.enableAllTerminfo;

      # fixed postgresql version to avoid cluster changes, see ./postgresql.nix
      services.postgresql.package = pkgs.postgresql_17;

      # bind mounted from /var/backup/postgresql/<name> on the host
      services.postgresqlBackup = lib.mkIf config.services.postgresql.enable {
        enable = lib.mkDefault true;
        startAt = "*-*-* 03:00:00";
        location = "/var/backup/postgresql";
        compression = "zstd";
      };
    };
  in {
    options.server.containers = {
      instances = lib.mkOption {
        type = lib.types.attrsOf (lib.types.submodule ({
          name,
          config,
          ...
        }: {
          options = {
            id = lib.mkOption {
              type = lib.types.ints.between 1 254;
              description = "unique number of the container, its addresses are 10.233.<id>.{1,2}";
            };

            hostAddress = lib.mkOption {
              type = lib.types.str;
              readOnly = true;
              default = "10.233.${toString config.id}.1";
              description = "address of the host side of the veth pair";
            };

            localAddress = lib.mkOption {
              type = lib.types.str;
              readOnly = true;
              default = "10.233.${toString config.id}.2";
              description = "address of the container, where caddy forwards the requests to";
            };

            persist = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [];
              example = ["/var/lib/${name}"];
              description = "host directories bind mounted read-write at the same path inside the container";
            };

            forwardPorts = lib.mkOption {
              type = lib.types.listOf lib.types.port;
              default = [];
              description = "tcp ports of the host addresses forwarded to the same port of the container";
            };

            # bondsmith is a 4 GB raspberry pi 5 with 4 cores and swap, so every container gets
            # a hard memory cap and a share of the cpu, the services override them
            memoryMax = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = "1G";
              description = "MemoryMax of container@<name>, the kernel kills inside the container past it";
            };

            memoryHigh = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              example = "768M";
              description = "MemoryHigh of container@<name>, past it the container is throttled and pushed to swap";
            };

            cpuWeight = lib.mkOption {
              type = lib.types.ints.between 1 10000;
              default = 100;
              description = "CPUWeight of container@<name>, its share of the cpu when the host is busy";
            };

            cpuQuota = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              example = "200%";
              description = "CPUQuota of container@<name>, 100% per core";
            };

            startTimeout = lib.mkOption {
              type = lib.types.str;
              default = "5min";
              description = "how long the container may take to boot, the pi starts them all at once";
            };

            stopTimeout = lib.mkOption {
              type = lib.types.str;
              default = "3min";
              description = "how long the container may take to shut down, longer than its slowest unit";
            };

            config = lib.mkOption {
              type = lib.types.deferredModule;
              default = {};
              description = "nixos configuration of the container";
            };
          };
        }));
        default = {};
        description = "service containers, by name";
      };

      nameservers = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = ["1.1.1.1" "9.9.9.9"];
        description = "dns servers used inside the containers";
      };
    };

    config = lib.mkIf (cfg.instances != {}) {
      assertions = [
        {
          assertion = let
            ids = lib.mapAttrsToList (_: c: c.id) cfg.instances;
          in
            lib.length ids == lib.length (lib.unique ids);
          message = "server.containers: every container needs a different id";
        }
      ];

      containers =
        cfg.instances
        |> lib.mapAttrs (name: c: {
          autoStart = true;
          privateNetwork = true;
          timeoutStartSec = c.startTimeout;
          inherit (c) hostAddress localAddress;

          forwardPorts = map (port: {hostPort = port;}) c.forwardPorts;

          bindMounts =
            mounts name c
            |> lib.mapAttrs (_: hostPath: {
              inherit hostPath;
              isReadOnly = false;
            });

          config.imports = [common c.config];
        });

      # nspawn refuses to bind mount missing directories
      systemd.services =
        cfg.instances
        |> lib.mapAttrs' (name: c:
          lib.nameValuePair "container@${name}" {
            preStart = ''
              mkdir -p -m 0700 ${lib.escapeShellArgs (lib.attrValues (mounts name c))}
            '';

            serviceConfig =
              {
                CPUWeight = c.cpuWeight;
                TimeoutStopSec = c.stopTimeout;
              }
              // lib.optionalAttrs (c.memoryMax != null) {MemoryMax = c.memoryMax;}
              // lib.optionalAttrs (c.memoryHigh != null) {MemoryHigh = c.memoryHigh;}
              // lib.optionalAttrs (c.cpuQuota != null) {CPUQuota = c.cpuQuota;};
          });

      # outgoing traffic of the containers, eg immich machine learning models
      networking.nat = {
        enable = true;
        internalInterfaces = ["ve-+"];
      };

      networking.networkmanager.unmanaged = ["interface-name:ve-*"];
    };
  };
}

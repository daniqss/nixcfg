# declarative nixos containers (systemd-nspawn) for the server services
#
# every service gets its own container with its own dependencies (postgresql, redis...),
# so e.g. immich's postgres with vectorchord never shares a cluster with forgejo's
#
# networking: each container has a private veth pair
#   host      10.233.<id>.1  (ve-<name>)
#   container 10.233.<id>.2  (eth0)
# caddy on the host reaches the containers at their local address, the containers reach
# the internet through nat, and forwardPorts exposes extra ports only on forwardInterface
# (tailscale), see the nat rules below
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
    #
    # a container with postgresql keeps its cluster on the host too, so it outlives
    # `nixos-container destroy` and is easy to find
    #   /var/lib/postgresql-containers/<name>  live cluster (/var/lib/postgresql inside),
    #                                          not backed up as is, it changes while copied
    #   /var/backup/postgresql/<name>          nightly dumps (/var/backup/postgresql inside),
    #                                          what ./backup.nix sends off the pi
    mounts = name: c:
      lib.genAttrs c.persist (path: path)
      // lib.optionalAttrs config.containers.${name}.config.services.postgresql.enable {
        "/var/lib/postgresql" = "/var/lib/postgresql-containers/${name}";
        "/var/backup/postgresql" = "/var/backup/postgresql/${name}";
      };

    # shared by every container
    common = c: {config, ...}: {
      # reuse the host pkgs, faster evaluation and same overlays
      nixpkgs.pkgs = pkgs;
      # the release the containers were first created with, the host follows its own release
      system.stateVersion = "26.11";

      # the host resolv.conf points to magicdns, unreachable from the private network,
      # so they ask the blocky of the host at their side of the veth (see dns.nix),
      # or public resolvers where there's no blocky
      networking.useHostResolvConf = false;
      networking.nameservers =
        if cfg.nameservers != null
        then cfg.nameservers
        else if hostConfig.services.blocky.enable
        then [c.hostAddress]
        else ["1.1.1.1" "9.9.9.9"];

      # same terminals as the host, for consoles attached with machinectl shell
      environment.enableAllTerminfo = hostConfig.environment.enableAllTerminfo;

      # fixed postgresql version, a new major needs a dump and restore of every cluster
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

            # https services, caddy on the host terminates tls and forwards to the container
            ingress = lib.mkOption {
              type = lib.types.attrsOf (lib.types.submodule {
                options = {
                  port = lib.mkOption {
                    type = lib.types.port;
                    description = "http port of the container";
                  };

                  root = lib.mkOption {
                    type = lib.types.bool;
                    default = false;
                    description = "also serve it at the bare domain, with the tailscale certificate";
                  };
                };
              });
              default = {};
              example = {photos.port = 2283;};
              description = "served at <subdomain>.<caddy domain>, see caddy.nix";
            };

            subdomains = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [];
              description = "names resolved to the server on the tailnet hosts without a caddy vhost, eg to reach forwardPorts";
            };

            forwardPorts = lib.mkOption {
              type = lib.types.listOf lib.types.port;
              default = [];
              description = "tcp ports of the host forwarded to the same port of the container, only from forwardInterface";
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

      forwardInterface = lib.mkOption {
        type = lib.types.str;
        default = config.services.tailscale.interfaceName;
        defaultText = lib.literalExpression "config.services.tailscale.interfaceName";
        description = "only interface whose traffic reaches the forwardPorts, and the one the containers can't open connections to";
      };

      nameservers = lib.mkOption {
        type = lib.types.nullOr (lib.types.listOf lib.types.str);
        default = null;
        description = "dns servers used inside the containers, null for the blocky of the host at the host address of each container, or public resolvers without blocky";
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
        {
          assertion = let
            subdomains = lib.concatMap (c: lib.attrNames c.ingress) (lib.attrValues cfg.instances);
          in
            lib.length subdomains == lib.length (lib.unique subdomains);
          message = "server.containers: an ingress subdomain is used by two containers";
        }
        {
          assertion = !config.networking.nftables.enable;
          message = "server.containers: the forwardPorts rules are written for the iptables firewall";
        }
      ];

      server.caddy = let
        ingresses =
          cfg.instances
          |> lib.mapAttrsToList (_: c:
            lib.mapAttrsToList (subdomain: i: {
              inherit subdomain;
              inherit (i) root;
              upstream = "http://${c.localAddress}:${toString i.port}";
            })
            c.ingress)
          |> lib.concatLists;
        roots = lib.filter (i: i.root) ingresses;
      in {
        proxies = lib.listToAttrs (map (i: lib.nameValuePair i.subdomain {inherit (i) upstream;}) ingresses);
        root = lib.mkIf (roots != []) (lib.mkDefault (lib.head roots).upstream);
        subdomains = lib.concatMap (c: c.subdomains) (lib.attrValues cfg.instances);
      };

      containers =
        cfg.instances
        |> lib.mapAttrs (name: c: {
          autoStart = true;
          privateNetwork = true;
          timeoutStartSec = c.startTimeout;
          inherit (c) hostAddress localAddress;

          bindMounts =
            mounts name c
            |> lib.mapAttrs (_: hostPath: {
              inherit hostPath;
              isReadOnly = false;
            });

          config.imports = [(common c) c.config];
        });

      # nspawn refuses to bind mount missing directories
      systemd.services =
        cfg.instances
        |> lib.mapAttrs' (name: c:
          lib.nameValuePair "container@${name}" {
            # their dns server, see common
            wants = lib.optional config.services.blocky.enable "blocky.service";
            after = lib.optional config.services.blocky.enable "blocky.service";

            # only new directories get 0700, existing ones keep their mode
            preStart = ''
              dirs=(${lib.escapeShellArgs (lib.attrValues (mounts name c))})
              for dir in "''${dirs[@]}"; do
                if [ ! -d "$dir" ]; then
                  mkdir -p "$(dirname "$dir")"
                  mkdir -m 0700 "$dir"
                fi
              done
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
      #
      # forwardPorts don't use nspawn's --port, it dnats the port on every host address (lan
      # included) before the INPUT firewall ever sees it. these dnat only what comes in through
      # forwardInterface, and the containers can't open connections into the tailnet, only
      # answer the forwarded ones
      # the rules are iptables (iptables-nft on bondsmith), the backend the firewall uses here
      networking.nat = let
        ipt = "iptables -w";
        chain = "nixos-containers-fwd";
      in {
        enable = true;
        internalInterfaces = ["ve-+"];

        extraCommands = ''
          ${lib.concatStrings (lib.mapAttrsToList (_: c:
            lib.concatMapStrings (port: ''
              ${ipt} -t nat -A nixos-nat-pre -i ${cfg.forwardInterface} -p tcp --dport ${toString port} \
                -j DNAT --to-destination ${c.localAddress}:${toString port}
            '')
            c.forwardPorts)
          cfg.instances)}

          # mangle runs before tailscale's ts-forward accepts everything going to the tailnet
          ${ipt} -t mangle -N ${chain}
          ${ipt} -t mangle -A ${chain} -i ve-+ -o ${cfg.forwardInterface} -m conntrack --ctstate NEW -j DROP
          ${ipt} -t mangle -A FORWARD -j ${chain}
        '';

        # also run before extraCommands, so a firewall reload doesn't duplicate the chain
        extraStopCommands = ''
          ${ipt} -t mangle -D FORWARD -j ${chain} 2>/dev/null || true
          ${ipt} -t mangle -F ${chain} 2>/dev/null || true
          ${ipt} -t mangle -X ${chain} 2>/dev/null || true
        '';
      };

      networking.networkmanager.unmanaged = ["interface-name:ve-*"];
    };
  };
}

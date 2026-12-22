{self, ...}: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    cfg = config.common.dns;
  in {
    options.common.dns = {
      client = {
        blocked = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = ["instagram" "twitter"];
          description = "domain sets the homelab dns blocks for this machine";
        };
      };

      server = {
        enable = lib.mkEnableOption "enable Blocky DNS server";

        address = lib.mkOption {
          type = lib.types.str;
          default = config.server.caddy.address;
          defaultText = lib.literalExpression "config.server.caddy.address";
          description = "tailscale ip blocky listens on";
        };

        # *.domain matches the domain and all its subdomains
        sets = lib.mkOption {
          type = lib.types.attrsOf lib.types.lines;
          description = "named sets of blocked domains, the clients pick which ones they get";
          default = {
            instagram = ''
              # instagram and threads
              *.instagram.com
              *.cdninstagram.com
              *.instagr.am
              *.ig.me
              *.threads.net
              *.threads.com
            '';

            twitter = ''
              *.x.com
              *.twitter.com
              *.twimg.com
              *.twttr.com
              *.t.co
            '';

            reddit = ''
              *.reddit.com
              *.redd.it
              *.redditmedia.com
              *.redditstatic.com
              *.reddituploads.com
            '';
          };
        };

        defaultBlocked = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = lib.attrNames cfg.server.sets;
          defaultText = lib.literalExpression "lib.attrNames config.common.dns.server.sets";
          description = "sets blocked for clients not listed in clients, like the phones";
        };

        # the nixos hosts are added from their common.dns.client.blocked
        clients = lib.mkOption {
          type = lib.types.attrsOf (lib.types.listOf lib.types.str);
          default = {};
          example = {"nothing-phone-1" = ["instagram" "twitter" "reddit"];};
          description = "tailscale machine name of each client and the sets blocked for it";
        };
      };
    };

    config = lib.mkIf cfg.server.enable {
      common.dns.server.clients =
        self.nixosConfigurations
        |> lib.filterAttrs (_: host: host.config.common.tailscale.enable)
        |> lib.mapAttrs (_: host: host.config.common.dns.client.blocked);

      assertions =
        cfg.server.clients
        // {default = cfg.server.defaultBlocked;}
        |> lib.mapAttrsToList (client: blocked: {
          assertion = lib.all (set: cfg.server.sets ? ${set}) blocked;
          message = "common.dns: ${client} blocks unknown sets ${toString (lib.subtractLists (lib.attrNames cfg.server.sets) blocked)}";
        });

      services.blocky = {
        enable = true;
        settings = {
          # the tailnet, and the service containers at their side of the veth, see
          # ../services/containers.nix. ip_nonlocal_bind below lets it bind the veth
          # addresses before the containers are up
          ports.dns =
            [cfg.server.address]
            ++ lib.mapAttrsToList (_: c: c.hostAddress) config.server.containers.instances
            |> map (address: "${address}:53")
            |> lib.concatStringsSep ",";

          upstreams.groups.default = [
            "https://1.1.1.1/dns-query"
            "https://9.9.9.9/dns-query"
          ];

          # magicdns resolves the tailscale ips back to <machine>.<tailnet>.ts.net
          clientLookup.upstream = "100.100.100.100";

          blocking = {
            denylists =
              lib.mapAttrs (_: domains: [domains]) cfg.server.sets
              # blocky falls back to the default group for clients without groups,
              # so the unrestricted ones need a group that blocks nothing
              // {none = ["# nothing blocked\n"];};

            clientGroupsBlock =
              cfg.server.clients
              |> lib.mapAttrs' (client: blocked:
                lib.nameValuePair "${client}.*" (
                  if blocked == []
                  then ["none"]
                  else blocked
                ))
              |> (groups: groups // {default = cfg.server.defaultBlocked;});
          };
        };
      };

      # tailscale may not have assigned the ip yet when blocky starts
      boot.kernel.sysctl."net.ipv4.ip_nonlocal_bind" = 1;
      systemd.services.blocky.after = ["tailscaled.service"];

      networking.firewall.interfaces = let
        dns = {
          allowedTCPPorts = [53];
          allowedUDPPorts = [53];
        };
      in
        {${config.services.tailscale.interfaceName} = dns;}
        // lib.optionalAttrs (config.server.containers.instances != {}) {
          # iptables wildcard, every container veth
          "ve-+" = dns;
        };
    };
  };
}

{inputs, ...}: let
  # nixcraft's nixos module reads instance.openFirewall but never declares it,
  # drop this once upstream does
  openFirewallFix = {lib, ...}: {
    options.nixcraft.server.instances = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submoduleWith {
        modules = [
          {
            options.openFirewall = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
          }
        ];
      });
    };
  };
in {
  flake.modules.nixos.default = {
    lib,
    config,
    pkgs,
    ...
  }: let
    cfg = config.server.minecraft;
    all = import ./_instances.nix {inherit pkgs;};
    instances = lib.getAttrs cfg.instances all;
    container = config.server.containers.instances.minecraft;

    # the ids nixcraft already had on the host (bondsmith),
    # owners of the bind mounted data, so the data needs no chown
    uid = 991;
    gid = 985;
  in {
    options.server.minecraft = {
      enable = lib.mkEnableOption "enable minecraft server profile";

      instances = lib.mkOption {
        type = lib.types.listOf (lib.types.enum (lib.attrNames all));
        default = lib.attrNames all;
        example = ["ferreiros"];
        description = "instances from _instances.nix this host serves";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = let
        ports = instances |> lib.attrValues |> map (minecraft: minecraft.port);
      in [
        {
          assertion = lib.length ports == lib.length (lib.unique ports);
          message = "server.minecraft.instances: ${toString cfg.instances} share a port, give each its own in _instances.nix";
        }
      ];

      # every server in one container with nixcraft, see containers.nix
      server.containers.instances.minecraft = {
        id = 3;
        persist = ["/var/lib/nixcraft"];

        # players join at <slug>.<domain>:<port>, plain minecraft protocol with no vhost,
        # the name only has to resolve on the tailnet hosts
        subdomains = instances |> lib.attrValues |> map (minecraft: minecraft.slug);

        # the heaps of every server plus the jvm overhead, and the cpu before immich's jobs
        memoryMax = "${toString (instances |> lib.attrValues |> map (minecraft: minecraft.server.java.memory or 2048) |> lib.foldl' lib.add 768)}M";
        cpuWeight = 400;
        # each server saves its world on stop for up to 2 minutes, see TimeoutStopSec below
        stopTimeout = "4min";

        # nixcraft brings no openFirewall of its own
        forwardPorts = instances |> lib.attrValues |> map (minecraft: minecraft.port);

        config = {
          imports = [inputs.nixcraft.nixosModules.default openFirewallFix];

          # instance dir is /var/lib/nixcraft/server/instances/<slug>, logs with
          # `journalctl -M minecraft -u nixcraft-server-<slug>`
          nixcraft = {
            enable = true;

            server.instances = lib.mapAttrs (_: minecraft: minecraft.server) instances;
          };

          users.users.nixcraft.uid = uid;
          users.groups.nixcraft = {inherit gid;};

          networking.firewall.allowedTCPPorts = container.forwardPorts;

          # TODO: use rex when finally configured
          systemd.services =
            instances
            |> lib.mapAttrs' (name: _:
              lib.nameValuePair "nixcraft-server-${name}" {
                serviceConfig.TimeoutStopSec = 120;
              });
        };
      };
    };
  };

  flake.modules.homeManager.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption mkOption types;
    cfg = config.graphical.gaming.minecraft;
    all = import ./_instances.nix {inherit pkgs;};

    # nixcraft only prints the microsoft device code to stderr,
    # so the game is opened in a terminal only when the cached session can't be refreshed silently
    launcher = name: let
      instance = config.nixcraft.client.instances.${name};
      auth = lib.getExe inputs.nixcraft.packages.${pkgs.stdenv.hostPlatform.system}.client-auth;
      bin = lib.getExe instance.binEntry.finalBin;
    in
      pkgs.writeShellScript "nixcraft-${name}-launcher" ''
        if ${auth} --auth-dir ${instance.account.authDir} refresh --uuid ${instance.account.uuid} >/dev/null 2>&1; then
          exec ${bin}
        fi
        exec ${lib.getExe config.graphical.emulators.default} -e ${bin}
      '';
  in {
    imports = [inputs.nixcraft.homeModules.default];

    options.graphical.gaming.minecraft = {
      enable = mkEnableOption "enable declarative minecraft client";

      instances = mkOption {
        type = types.listOf (types.enum (lib.attrNames all));
        default = lib.attrNames all;
        example = ["ferreiros"];
        description = "instances from _instances.nix installed on this host";
      };

      lowEnd = mkOption {
        type = types.bool;
        default = config.host.isLaptop;
        description = "cheaper graphics defaults, for hosts that can't take the desktop settings";
      };

      shaders = mkOption {
        type = types.bool;
        default = !cfg.lowEnd;
        description = "turn the instance shader pack on in iris, iris stays installed either way";
      };

      memory = mkOption {
        type = types.int;
        default =
          if cfg.lowEnd
          then 4096
          else 8192;
        description = "client heap in MiB";
      };

      options = mkOption {
        type = types.attrsOf types.anything;
        default = {};
        example = {"key_key.hotbar.1" = "key.keyboard.1";};
        description = "host specific options.txt entries, applied over the shared ones";
      };

      extraMods = mkOption {
        type = types.attrsOf types.package;
        default = {};
        description = "host specific client mods, added to every instance";
      };
    };

    config = mkIf cfg.enable {
      nixcraft = {
        enable = true;

        client = {
          shared = {
            files."screenshots".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Pictures/screenshots";

            # username is verified against the authenticated profile,
            # uuid picks which cached account to use.
            # the first launch prints a device code for microsoft.com/link and caches the tokens under ~/.local/share/nixcraft/client/auth,
            # `nixcraft-client-auth login` does the same by hand
            account = {
              username = "ranicocs";
              uuid = "adce2a00-a1de-4904-a8d6-4474668a0a15";
              offline = false;
            };

            optionsTxt =
              {
                fullscreen = false;
                guiScale = 2;
                narrator = 0;

                # pov of 100 degrees, calculated to fov with `degrees = 40 * value + 70`
                fov = 0.75;
                gamma = 1.0;

                # values are written verbatim and minecraft wants this one quoted
                graphicsPreset = ''"fancy"'';
                preferredGraphicsBackend = ''"vulkan"'';

                advancedItemTooltips = true;

                "key_key.hotbar.1" = "key.mouse.5";
                "key_key.hotbar.2" = "key.mouse.4";
                "key_key.hotbar.3" = "key.keyboard.3";
                "key_key.hotbar.4" = "key.keyboard.4";
                "key_key.hotbar.5" = "key.keyboard.r";
                "key_key.hotbar.6" = "key.keyboard.f";
                "key_key.hotbar.7" = "key.keyboard.c";
                "key_key.hotbar.8" = "key.keyboard.x";
                "key_key.hotbar.9" = "key.keyboard.z";

                "key_key.togglePerspective" = "key.keyboard.tab";
                "key_key.swapOffhand" = "key.keyboard.g";

                "key_key.playerlist" = "key.keyboard.f5";
              }
              // lib.optionalAttrs cfg.lowEnd {
                graphicsPreset = ''"fast"'';
                renderDistance = 8;
                simulationDistance = 6;
                entityShadows = false;
                biomeBlendRadius = 0;
                mipmapLevels = 2;
                # decreased
                particles = 1;
              }
              // cfg.options;
          };

          instances =
            lib.getAttrs cfg.instances all
            |> lib.mapAttrs (name: minecraft:
              lib.recursiveUpdate minecraft.client {
                desktopEntry.extraConfig.exec = "${launcher name}";
                java.memory = cfg.memory;
                mods = minecraft.client.mods ++ lib.attrValues cfg.extraMods;
                # merged at launch, so this flips shaders without losing the rest of the iris settings
                files."config/iris.properties".value.enableShaders = cfg.shaders;
              });
        };
      };
    };
  };
}

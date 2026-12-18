{pkgs}: let
  inherit (pkgs) lib;

  # the launcher replaces PATH with runtimePrograms and points LD_LIBRARY_PATH at the game libs,
  # so the handler xdg-open picks (nautilus, a browser) isn't found or loads the wrong libs.
  # this hands the session environment back before opening anything
  xdg-open = pkgs.writeShellScriptBin "xdg-open" ''
    unset LD_LIBRARY_PATH DRI_PRIME __GLX_VENDOR_LIBRARY_NAME __GL_THREADED_OPTIMIZATIONS \
      __NV_PRIME_RENDER_OFFLOAD __NV_PRIME_RENDER_OFFLOAD_PROVIDER __VK_LAYER_NV_optimus
    export PATH="/etc/profiles/per-user/$USER/bin:$HOME/.nix-profile/bin:/run/wrappers/bin:/run/current-system/sw/bin:$PATH"
    exec ${pkgs.xdg-utils}/bin/xdg-open "$@"
  '';
in
  {
    name,
    slug ? lib.toLower (lib.replaceStrings [" "] ["-"] name),
    version,
    loaderVersion,
    port ? 25565,
    whitelist ? null,
    ops ? null,
    icon ? null,
    mods ? {},
    clientMods ? {},
    shaderPack ? null,
    server ? {},
    client ? {},
  }: {
    inherit name slug version loaderVersion port mods clientMods;
    server =
      lib.recursiveUpdate {
        enable = true;

        inherit version;

        agreeToEula = true;

        fabricLoader = {
          enable = true;
          version = loaderVersion;
        };

        # nixcraft names each jar after its store path,
        # the attribute names are only ours to read
        mods = lib.attrValues mods;

        serverProperties =
          {
            motd = name;
            server-port = port;
          }
          // lib.optionalAttrs (whitelist != null) {
            white-list = true;
            enforce-whitelist = true;
          };

        # the nixos module runs this wrapper as the unit's ExecStart
        binEntry.name = "${slug}-server";

        service = {
          enable = true;
          autoStart = true;
        };

        files =
          lib.optionalAttrs (icon != null) {
            "server-icon.png".source = icon;
          }
          // lib.optionalAttrs (whitelist != null) {
            # copied, not symlinked, so `/whitelist add` still works until the next restart
            "whitelist.json" = {
              method = "copy";
              text = builtins.toJSON (lib.mapAttrsToList (name: uuid: {inherit name uuid;}) whitelist);
            };
          }
          // lib.optionalAttrs (ops != null) {
            # java has no allow-cheats, commands come from op level 4
            "ops.json" = {
              method = "copy";
              text = builtins.toJSON (lib.mapAttrsToList (name: uuid: {
                  inherit name uuid;
                  level = 4;
                  bypassesPlayerLimit = false;
                })
                ops);
            };
          };
      }
      server;

    client =
      lib.recursiveUpdate {
        enable = true;

        inherit version;

        fabricLoader = {
          enable = true;
          version = loaderVersion;
        };

        mods = lib.attrValues (mods // clientMods);

        runtimePrograms = [xdg-open pkgs.pciutils];

        envVars.SDL_VIDEO_DRIVER = "wayland";

        files = lib.optionalAttrs (shaderPack != null) {
          "shaderpacks/${shaderPack.name}".source = shaderPack;
          # merged at launch, not symlinked, because iris rewrites it on every apply
          # and the settings it writes from its menu should survive
          "config/iris.properties" = {
            method = "merge";
            type = "properties";
            value = {
              enableShaders = true;
              shaderPack = shaderPack.name;
            };
          };
        };

        binEntry = {
          enable = true;
          name = slug;
        };

        desktopEntry = {
          enable = true;
          inherit name;

          extraConfig =
            {
              terminal = false;
              genericName = "Minecraft";
              comment = "Minecraft ${version} (${slug})";
              settings.Keywords = "${slug};minecraft;";
              categories = ["Game"];
              settings.StartupWMClass = "com.mojang.minecraft";
            }
            // lib.optionalAttrs (icon != null) {
              icon = "${icon}";
            };
        };
      }
      client;
  }

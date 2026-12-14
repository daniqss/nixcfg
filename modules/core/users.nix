# users of a nixos host, each one gets the shared home-manager module and the one named after it
{self, ...}: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    inherit (lib) mkOption types;
    cfg = config.nixcfg;

    admins = cfg.users |> lib.filterAttrs (_: user: user.admin) |> lib.attrNames;
  in {
    options.nixcfg = {
      users = mkOption {
        default = {};
        description = "users of this host, home-manager imports `flake.modules.homeManager.default` and `.<name>` for each";
        type = types.attrsOf (types.submodule {
          options = {
            admin = mkOption {
              type = types.bool;
              default = false;
              description = "whether the user administers the host, gets wheel and the personal services (syncthing, ssh keys...)";
            };

            homeModules = mkOption {
              type = types.listOf types.deferredModule;
              default = [];
              description = "extra home-manager modules for this user on this host";
            };
          };
        });
      };

      admin = mkOption {
        type = types.str;
        readOnly = true;
        default =
          if admins == []
          then throw "nixcfg.users needs an admin"
          else lib.head admins;
        defaultText = lib.literalMD "the user with `admin = true`";
        description = "the user administering the host";
      };
    };

    config = {
      assertions = [
        {
          assertion = lib.length admins == 1;
          message = "nixcfg.users needs exactly one admin, got: ${toString admins}";
        }
      ];

      users.users =
        cfg.users
        |> lib.mapAttrs (name: user: {
          isNormalUser = true;
          description = lib.mkDefault name;
          extraGroups = lib.optional user.admin "wheel";
        });

      home-manager = {
        users =
          cfg.users
          |> lib.mapAttrs (name: user: {
            imports = user.homeModules ++ [self.modules.homeManager.default self.modules.homeManager.${name}];
          });

        sharedModules = [
          {
            platform.isNixOS = true;
            host.isLaptop = lib.mkDefault config.host.isLaptop;
          }
        ];
      };
    };
  };
}

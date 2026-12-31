{self, ...}: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    inherit (lib) mkOption types;
    cfg = config.host;

    admins = cfg.users |> lib.filterAttrs (_: user: user.admin) |> lib.attrNames;
  in {
    options.host = {
      users = mkOption {
        default = {};
        description = "users of this host, set from the flake level hosts.<name>.users";
        type = types.attrsOf (types.submodule ({name, ...}: {
          options = {
            admin = mkOption {
              type = types.bool;
              default = false;
            };

            profile = mkOption {
              type = types.str;
              default = name;
            };
          };
        }));
      };

      admin = mkOption {
        type = types.str;
        readOnly = true;
        default = lib.head admins;
        description = "the user owning the host, runs the personal services (syncthing, ssh keys, gpg signing...)";
      };
    };

    config = {
      assertions = [
        {
          assertion = lib.length admins == 1;
          message = "host.users needs exactly one admin, got: ${toString admins}";
        }
      ];

      users.users =
        cfg.users
        |> lib.mapAttrs (name: _user: {
          isNormalUser = true;
          description = lib.mkDefault name;
          extraGroups = ["wheel"];
        });

      home-manager = {
        users =
          cfg.users
          |> lib.mapAttrs (_: user: {
            imports = [
              self.modules.homeManager.default
              (self.modules.homeManager.${user.profile} or {})
            ];
          });

        sharedModules = [{platform.isNixOS = true;}];
      };
    };
  };
}

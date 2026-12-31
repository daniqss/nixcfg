{self, ...}: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    inherit (lib) mkOption types;
    cfg = config.host;

    owners = cfg.users |> lib.filterAttrs (_: user: user.owner) |> lib.attrNames;
  in {
    options.host = {
      users = mkOption {
        default = {};
        description = "users of this host, set from the flake level hosts.<name>.users";
        type = types.attrsOf (types.submodule ({name, ...}: {
          options = {
            owner = mkOption {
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

      owner = mkOption {
        type = types.str;
        readOnly = true;
        default = lib.head owners;
        description = "the user owning the host, runs the personal services (syncthing, ssh keys, gpg signing...)";
      };
    };

    config = {
      assertions = [
        {
          assertion = lib.length owners == 1;
          message = "host.users needs exactly one owner, got: ${toString owners}";
        }
      ];

      users.users =
        cfg.users
        |> lib.mapAttrs (name: _: {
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

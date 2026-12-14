# users of a nixos host, each one gets the shared home-manager module and the one named after it
{
  inputs,
  self,
  ...
}: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    inherit (lib) mkOption types;
    cfg = config.nixcfg;

    admins = cfg.users |> lib.filterAttrs (_: user: user.admin) |> lib.attrNames;
    admin = lib.head admins;

    # TODO: replace these with options shared with home-manager
    legacyArgs = {
      inherit (config._module.args) hostname;
      username = admin;
      hmDir = admin;
      inherit (cfg.users.${admin}) flakeDir;
      inherit (config.nixpkgs.hostPlatform) system;
      inherit (config.host) isLaptop;
      isNixOS = true;
    };
  in {
    options = {
      host.isLaptop = lib.mkEnableOption "laptop specific config, like battery friendly defaults";

      nixcfg.users = mkOption {
        default = {};
        description = "users of this host, home-manager imports `flake.modules.homeManager.default` and `.<name>` for each";
        type = types.attrsOf (types.submodule ({name, ...}: {
          options = {
            admin = mkOption {
              type = types.bool;
              default = false;
              description = "whether the user administers the host";
            };

            flakeDir = mkOption {
              type = types.str;
              default = "/home/${name}/nixcfg";
              description = "where the user keeps this repo";
            };

            homeModules = mkOption {
              type = types.listOf types.deferredModule;
              default = [];
              description = "extra home-manager modules for this user on this host";
            };
          };
        }));
      };
    };

    config = {
      assertions = [
        {
          assertion = lib.length admins == 1;
          message = "nixcfg.users needs exactly one admin, got: ${toString admins}";
        }
      ];

      _module.args = removeAttrs legacyArgs ["hostname"];

      home-manager = {
        extraSpecialArgs =
          legacyArgs
          // {
            inherit inputs;
            outputs = self;
          };

        users =
          cfg.users
          |> lib.mapAttrs (name: user: {
            imports = user.homeModules ++ [self.modules.homeManager.default self.modules.homeManager.${name}];
          });
      };
    };
  };
}

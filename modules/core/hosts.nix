{
  inputs,
  self,
  lib,
  config,
  ...
}: let
  inherit (lib) mkOption types;

  hostDir = name: ../hosts + "/${name}";
  optionalFile = path: lib.optional (builtins.pathExists path) path;

  commonOptions = {
    system = mkOption {
      type = types.str;
      description = "platform the configuration is built for";
    };

    isLaptop = mkOption {
      type = types.bool;
      default = false;
    };

    flakeDir = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "where this repo is cloned, null uses ~/nixcfg of the owner";
    };

    module = mkOption {
      type = types.deferredModule;
      default = {};
      description = "extra module for this host, on top of the files picked up from its directory";
    };
  };

  hostValues = name: host: {
    host =
      {
        inherit name;
        inherit (host) isLaptop;
      }
      // lib.optionalAttrs (host.flakeDir != null) {inherit (host) flakeDir;};
  };

  hostType = types.submodule {
    options =
      commonOptions
      // {
        users = mkOption {
          type = types.attrsOf (types.submodule ({name, ...}: {
            options = {
              owner = mkOption {
                type = types.bool;
                default = false;
                description = ''
                  whether the user owns the host and runs the personal services (syncthing, ssh keys, gpg signing...).
                  every user gets wheel
                '';
              };

              profile = mkOption {
                type = types.str;
                default = name;
                description = "home-manager profile from modules/users";
              };
            };
          }));
        };
      };
  };

  homeType = types.submodule {
    options =
      commonOptions
      // {
        profile = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "home-manager profile from modules/users, null uses the username";
        };
      };
  };
in {
  options = {
    hosts = mkOption {
      type = types.lazyAttrsOf hostType;
      default = {};
      description = ''
        nixos hosts, by hostname. modules/hosts/<hostname>/ provides _configuration.nix,
        _hardware-configuration.nix, _disko.nix and _<user>.nix for each user's home, all optional
      '';
    };

    homes = mkOption {
      type = types.lazyAttrsOf homeType;
      default = {};
      description = "standalone home-manager configurations for foreign distros, by user@hostname, with modules/hosts/<hostname>/_<user>.nix";
    };
  };

  config.flake = {
    nixosConfigurations =
      config.hosts
      |> lib.mapAttrs (name: host: let
        dir = hostDir name;
      in
        inputs.nixpkgs.lib.nixosSystem {
          modules =
            [
              (hostValues name host)
              {
                nixpkgs.hostPlatform = host.system;

                host.users = host.users |> lib.mapAttrs (_: user: {inherit (user) owner profile;});

                home-manager.users =
                  host.users
                  |> lib.mapAttrs (user: _: {imports = optionalFile (dir + "/_${user}.nix");});
              }
              host.module
              self.modules.nixos.default
            ]
            ++ optionalFile (dir + "/_configuration.nix")
            ++ optionalFile (dir + "/_hardware-configuration.nix")
            ++ optionalFile (dir + "/_disko.nix");
        });

    homeConfigurations =
      config.homes
      |> lib.mapAttrs (name: home: let
        username = lib.head (lib.splitString "@" name);
        hostname = lib.last (lib.splitString "@" name);
        profile =
          if home.profile != null
          then home.profile
          else username;
      in
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = import inputs.nixpkgs {
            inherit (home) system;
            config.allowUnfree = true;
            overlays = lib.attrValues self.overlays;
          };

          modules =
            [
              (hostValues hostname home)
              {
                home = {
                  inherit username;
                  homeDirectory = "/home/${username}";
                };
              }
              home.module
              self.modules.homeManager.default
              (self.modules.homeManager.${profile} or {})
            ]
            ++ optionalFile (hostDir hostname + "/_${username}.nix");
        });
  };
}

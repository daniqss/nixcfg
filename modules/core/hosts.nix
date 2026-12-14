# hosts declare themselves under `configurations`, this turns them into flake outputs
{
  inputs,
  self,
  lib,
  config,
  ...
}: let
  inherit (lib) mkOption types;

  configurationType = types.submodule {
    options = {
      system = mkOption {
        type = types.str;
        description = "platform the configuration is built for";
      };

      module = mkOption {
        type = types.deferredModule;
        default = {};
        description = "the host's own module, on top of the shared default one";
      };
    };
  };
in {
  options.configurations = {
    nixos = mkOption {
      type = types.lazyAttrsOf configurationType;
      default = {};
      description = "nixos hosts, by hostname";
    };

    home = mkOption {
      type = types.lazyAttrsOf configurationType;
      default = {};
      description = "standalone home-manager configurations for foreign distros, by user@hostname";
    };
  };

  config.flake = {
    nixosConfigurations =
      config.configurations.nixos
      |> lib.mapAttrs (hostname: host:
        inputs.nixpkgs.lib.nixosSystem {
          inherit (host) system;

          modules = [
            {
              networking.hostName = hostname;
              nixpkgs.hostPlatform = host.system;
            }
            host.module
            self.modules.nixos.default
          ];
        });

    homeConfigurations =
      config.configurations.home
      |> lib.mapAttrs (name: home: let
        username = lib.head (lib.splitString "@" name);
      in
        inputs.home-manager.lib.homeManagerConfiguration {
          # on nixos these come from the system, here we build pkgs ourselves
          pkgs = import inputs.nixpkgs {
            inherit (home) system;
            config.allowUnfree = true;
            overlays = lib.attrValues self.overlays;
          };

          modules = [
            {
              home = {
                inherit username;
                homeDirectory = "/home/${username}";
              };
            }
            home.module
            self.modules.homeManager.default
          ];
        });
  };
}

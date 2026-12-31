# rust replacements for the perl and bash activation scripts
# https://github.com/manic-systems/nixos-core
{inputs, ...}: {
  flake.modules.nixos.default = {
    pkgs,
    config,
    lib,
    ...
  }: let
    cfg = config.common.nixos-core;
  in {
    imports = [inputs.nixos-core.nixosModules.default];

    options.common.nixos-core = {
      enable =
        lib.mkEnableOption "nixos-core for /etc and users activation"
        // {default = true;};

      stage2.enable =
        lib.mkEnableOption "nixos-core's stage-2 init"
        // {
          # only where the boot menu lets you pick the previous generation if it doesn't boot
          default = config.common.boot.enable && config.boot.loader.timeout != 0;
        };
    };

    config = lib.mkIf cfg.enable {
      system.nixos-core = {
        enable = true;
        # the flake package, built against its own nixpkgs pin, so it hits cache.manic.systems
        package = inputs.nixos-core.packages.${pkgs.stdenv.hostPlatform.system}.default;

        components = {
          etcActivation.enable = true;
          userGroupsActivation.enable = true;
          bootStage2.enable = cfg.stage2.enable;

          # nixpkgs dropped the scripted initrd, stage-1 is systemd's
          bootStage1.enable = false;
          initialRamdisk.enable = false;
          extraUtilsCommand.enable = false;
        };
      };
    };
  };
}

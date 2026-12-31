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
      enable = lib.mkEnableOption "nixos-core for /etc and users activation" // {default = true;};

      # only with a boot menu to pick the previous generation from
      stage2.enable =
        lib.mkEnableOption "nixos-core's stage-2 init"
        // {default = config.common.boot.enable && config.boot.loader.timeout != 0;};
    };

    config = lib.mkIf cfg.enable {
      system.nixos-core = {
        enable = true;
        package = inputs.nixos-core.packages.${pkgs.stdenv.hostPlatform.system}.default;

        components = {
          etcActivation.enable = true;
          userGroupsActivation.enable = true;
          bootStage2.enable = cfg.stage2.enable;

          # nixpkgs removed the scripted initrd these replace
          bootStage1.enable = false;
          initialRamdisk.enable = false;
          extraUtilsCommand.enable = false;
        };
      };
    };
  };
}

# base every nixos host is built on
{
  inputs,
  self,
  lib,
  ...
}: {
  flake.modules.nixos.core = {
    imports = [
      ../../nixos/profiles/common
      ../../nixos/profiles/desktop
      ../../nixos/profiles/server
      inputs.home-manager.nixosModules.home-manager
      inputs.disko.nixosModules.disko
    ];

    nixpkgs.config.allowUnfree = true;
    nixpkgs.overlays = lib.attrValues self.overlays;

    home-manager = {
      useGlobalPkgs = true;
      backupFileExtension = "bak";
      overwriteBackup = true;
    };
  };
}

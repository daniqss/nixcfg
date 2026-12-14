# base every nixos host is built on, features under modules/features add to it
{
  inputs,
  self,
  lib,
  ...
}: {
  flake.modules.nixos.default = {
    imports = [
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

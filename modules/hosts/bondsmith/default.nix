# rpi5 home server
{inputs, ...}: {
  configurations.nixos.bondsmith = {
    system = "aarch64-linux";

    module = {
      imports = with inputs.nixos-raspberrypi; [
        ./_configuration.nix
        ./_hardware-configuration.nix
        ./_disko.nix

        lib.inject-overlays
        nixosModules.trusted-nix-caches
        nixosModules.raspberry-pi-5.base
        # nixosModules.raspberry-pi-5.page-size-16k
        nixosModules.raspberry-pi-5.display-vc4
        nixosModules.raspberry-pi-5.bluetooth
      ];

      # the upstream modules read their own flake from this arg
      _module.args.nixos-raspberrypi = inputs.nixos-raspberrypi;

      nixcfg.users.daniqss = {
        admin = true;
        homeModules = [./_home.nix];
      };
    };
  };
}

# rpi5 home server
{inputs, ...}: {
  hosts.bondsmith = {
    system = "aarch64-linux";
    users.daniqss.admin = true;

    module = {
      imports = with inputs.nixos-raspberrypi; [
        lib.inject-overlays
        nixosModules.trusted-nix-caches
        nixosModules.raspberry-pi-5.base
        # nixosModules.raspberry-pi-5.page-size-16k
        nixosModules.raspberry-pi-5.display-vc4
        nixosModules.raspberry-pi-5.bluetooth
      ];

      # the upstream modules read their own flake from this arg
      _module.args.nixos-raspberrypi = inputs.nixos-raspberrypi;
    };
  };
}

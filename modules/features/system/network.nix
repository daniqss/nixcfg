_: {
  flake.modules.nixos.default = {
    lib,
    config,
    ...
  }: {
    networking.networkmanager.enable = true;
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;

    users.users = config.nixcfg.users |> lib.mapAttrs (_: _: {extraGroups = ["networkmanager"];});
  };
}

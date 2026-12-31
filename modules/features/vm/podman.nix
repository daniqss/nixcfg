_: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: {
    options.desktop.vm.podman.enable = lib.mkEnableOption "enable podman";

    config = lib.mkIf config.desktop.vm.podman.enable {
      virtualisation.podman = {
        enable = true;
        dockerCompat = true;
      };

      users.users.${config.host.owner}.extraGroups = ["podman"];
    };
  };
}

{inputs, ...}: {
  flake.modules.nixos.default = {
    config,
    lib,
    pkgs,
    ...
  }: {
    options.desktop.xdg-utils-nu.enable = lib.mkEnableOption "xdg-utils.nu" // {default = config.desktop.enable;};

    # shadowed in PATH, overlaying pkgs.xdg-utils would rebuild everything depending on it
    config.environment.systemPackages = lib.mkIf config.desktop.xdg-utils-nu.enable [
      (lib.hiPrio inputs.xdg-utils-nu.packages.${pkgs.stdenv.hostPlatform.system}.xdg-utils-nu)
    ];
  };
}

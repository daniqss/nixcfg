# nushell rewrite of xdg-utils
# https://github.com/manic-systems/xdg-utils.nu
{inputs, ...}: {
  flake.modules.nixos.default = {
    config,
    lib,
    pkgs,
    ...
  }: {
    options.desktop.xdg-utils-nu.enable =
      lib.mkEnableOption "xdg-utils.nu as xdg-open, xdg-mime and co"
      // {default = config.desktop.enable;};

    # shadows xdg-utils in PATH with a higher priority, replacing pkgs.xdg-utils in
    # an overlay would rebuild everything depending on it
    # wrappers that hardcode the original xdg-utils keep using it
    config = lib.mkIf config.desktop.xdg-utils-nu.enable {
      environment.systemPackages = [
        # the flake's own package, its plugins need nushell from unstable
        (lib.hiPrio inputs.xdg-utils-nu.packages.${pkgs.stdenv.hostPlatform.system}.xdg-utils-nu)
      ];
    };
  };
}

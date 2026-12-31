{
  inputs,
  config,
  lib,
  ...
}: {
  imports = [inputs.flake-parts.flakeModules.modules];

  systems = ["x86_64-linux" "aarch64-linux"];

  # flake-parts builds inputs' and pkgs from self.inputs, which tack inputs never reach
  perSystem = {system, ...}: {
    _module.args.inputs' = lib.mkForce (lib.mapAttrs (_: config.perInput system) inputs);

    _module.args.pkgs = import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
  };
}

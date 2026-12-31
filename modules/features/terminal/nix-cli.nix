{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (pkgs.stdenv.hostPlatform) system;
  in {
    home.packages = lib.mkIf config.terminal.enable [
      inputs.tack.packages.${system}.default
      inputs.rom.packages.${system}.default
      pkgs.dix
    ];
  };
}

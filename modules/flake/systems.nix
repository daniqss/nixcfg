{inputs, ...}: {
  imports = [
    # flake.modules.<class>.<name>, how features expose their nixos and home-manager modules
    inputs.flake-parts.flakeModules.modules
  ];

  systems = ["x86_64-linux" "aarch64-linux"];
}

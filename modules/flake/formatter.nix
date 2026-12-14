{inputs, ...}: {
  imports = [inputs.treefmt-nix.flakeModule];

  # sets formatter and checks.treefmt for each system
  perSystem.treefmt.imports = [../../treefmt.nix];
}

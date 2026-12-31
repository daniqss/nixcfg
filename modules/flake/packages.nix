{inputs, ...}: {
  perSystem = {
    pkgs,
    system,
    ...
  }: {
    packages = import ../../pkgs {inherit pkgs;};
    devShells = import ../../devshells {inherit pkgs inputs system;};
  };
}

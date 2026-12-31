_: {
  perSystem = {
    pkgs,
    inputs',
    ...
  }: {
    packages = import ../../pkgs {inherit pkgs;};
    devShells = import ../../devshells {inherit pkgs inputs';};
  };
}

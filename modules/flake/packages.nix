_: {
  perSystem = {pkgs, ...}: {
    packages = import ../../pkgs {inherit pkgs;};
    devShells = import ../../devshells {inherit pkgs;};
  };
}

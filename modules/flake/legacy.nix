# bridge to the pre flake-parts layout, shrinks as things move into modules/
{
  inputs,
  self,
  ...
}: let
  outputs = self;
in {
  flake = {
    lib = import ../../lib {inherit inputs outputs;};

    overlays = import ../../overlays {inherit inputs outputs;};
    templates = import ../../templates {inherit inputs outputs;};
    nixosConfigurations = import ../../hosts {inherit inputs outputs;};
    homeConfigurations = import ../../home {inherit outputs;};
  };
}

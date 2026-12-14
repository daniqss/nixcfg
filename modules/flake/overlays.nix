{inputs, ...}: {
  flake = {
    overlays = import ../../overlays {inherit inputs;};
    templates = import ../../templates {};
  };
}

_: {
  flake.modules.nixos.default = _: {
    security.sudo-rs.enable = true;
  };
}

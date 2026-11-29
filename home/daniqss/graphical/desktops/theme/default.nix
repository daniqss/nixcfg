{
  outputs,
  config,
  ...
}: {
  imports = [
    ./gtk.nix
    ./qt.nix
    ./matugen
  ];

  options.theme = outputs.lib.mkThemeOptions config.theme;
}

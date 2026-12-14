_: {
  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: {
    options.dev.langs.enable =
      lib.mkEnableOption "language servers and formatters"
      // {
        default = config.dev.enable || config.dev.editors.helix.enable || config.dev.editors.mitos.enable;
      };
  };
}

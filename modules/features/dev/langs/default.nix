# language servers and formatters, wanted wherever there is something to edit code with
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
        defaultText = lib.literalMD "whether `dev` or a terminal editor is enabled";
      };
  };
}

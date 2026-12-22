_: {
  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf mkOption types;
    cfg = config.dev.editors;

    # binary of each terminal editor that can be the default, and the module enabling it
    modules = {
      ms = "mitos";
      hx = "helix";
      nvim = "nvim";
    };
  in {
    options.dev.editors.default = mkOption {
      type = types.enum (builtins.attrNames modules);
      default = "ms";
      description = "editor used as EDITOR, VISUAL and git's core.editor";
    };

    config = mkIf config.dev.enable {
      assertions = [
        {
          assertion = cfg.${modules.${cfg.default}}.enable;
          message = "dev.editors.default is \"${cfg.default}\" but dev.editors.${modules.${cfg.default}}.enable is false";
        }
      ];

      home.sessionVariables = {
        EDITOR = cfg.default;
        VISUAL = cfg.default;
      };
    };
  };
}

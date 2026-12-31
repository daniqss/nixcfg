# mitos, a helix fork (https://mitos.computer), installed next to helix to try it out.
# there is no home-manager module, so the toml files are written by hand. mitos
# rejects unknown editor settings: after updating it, check `ms --migrate-config
# ~/.config/mitos/config.toml --stdout` for renamed keys
{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption;
    cfg = config.dev.editors.mitos;
    toml = pkgs.formats.toml {};
  in {
    options.dev.editors.mitos.enable = mkEnableOption "enable mitos editor";

    config = mkIf cfg.enable {
      home.sessionVariables = {
        EDITOR = "ms";
        VISUAL = "ms";
      };

      home.packages = [
        inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      xdg.configFile = {
        "mitos/config.toml".source = toml.generate "mitos-config.toml" {
          theme = config.theme.name;

          editor = {
            statusline.mode.color = true;
            bufferline.show = "multiple";

            # shows the hidden files that are tracked by git
            file-picker.hidden = false;

            cursor.shape = {
              normal = "block";
              insert = "bar";
              select = "underline";
            };
          };

          keys = let
            common = {
              "{" = "goto_previous_paragraph";
              "}" = "goto_next_paragraph";
              # mitos has these built in (also on C-k / C-j)
              "A-up" = "move_lines_up";
              "A-down" = "move_lines_down";
            };
          in {
            normal = common;
            select = common;
          };
        };

        "mitos/languages.toml".source = toml.generate "mitos-languages.toml" (import ./_languages.nix {
          inherit pkgs;
          nib = inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default;
        });

        # same theme as helix, see ../../desktop/theme/_themes.nix
        "mitos/themes/${config.theme.name}.toml".source =
          toml.generate "${config.theme.name}.toml" config.theme.colors.editor;
      };
    };
  };
}

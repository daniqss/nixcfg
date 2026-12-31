{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption;
    cfg = config.dev.editors.helix;
  in {
    options.dev.editors.helix.enable = mkEnableOption "enable helix editor";

    config = mkIf cfg.enable {
      home.sessionVariables = {
        EDITOR = "hx";
        VISUAL = "hx";
      };

      programs.helix = {
        enable = true;

        settings = {
          theme = config.theme.name;

          editor = {
            color-modes = true;
            bufferline = "multiple";

            # shows the hidden files that are tracked by git
            file-picker.hidden = false;

            cursor-shape = {
              normal = "block";
              insert = "bar";
              select = "underline";
            };
          };

          keys = let
            paragraphs = {
              "{" = "goto_prev_paragraph";
              "}" = "goto_next_paragraph";
            };

            moveLines = {
              "A-up" = ["extend_to_line_bounds" "delete_selection" "move_line_up" "paste_before"];
              "A-down" = ["extend_to_line_bounds" "delete_selection" "paste_after"];
            };

            common = paragraphs // moveLines;
          in {
            normal = common;
            select = common;
          };
        };

        # see ../../desktop/theme/_themes.nix
        themes.${config.theme.name} = config.theme.colors.editor;

        languages = import ./_languages.nix {
          inherit pkgs;
          nib = inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default;
        };
      };
    };
  };
}

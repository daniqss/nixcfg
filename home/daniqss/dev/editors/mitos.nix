# mitos, a helix fork (https://mitos.computer), installed next to helix to try it out.
# there is no home-manager module, so the toml files are written by hand. mitos
# rejects unknown editor settings: after updating it, check `ms --migrate-config
# ~/.config/mitos/config.toml --stdout` for renamed keys
{
  inputs,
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
    home.packages = [inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default];

    xdg.configFile = {
      "mitos/config.toml".source = toml.generate "mitos-config.toml" {
        theme = "monokai_pro_spectrum_custom";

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

      "mitos/languages.toml".source =
        toml.generate "mitos-languages.toml" (import ./languages.nix {inherit pkgs;});

      # mitos doesn't bundle helix's monokai_pro_spectrum, so it is rebuilt here on
      # top of monokai_pro with the spectrum palette, plus the same tweaks as helix
      "mitos/themes/monokai_pro_spectrum_custom.toml".source = toml.generate "monokai_pro_spectrum_custom.toml" {
        inherits = "monokai_pro";
        "ui.background" = {};
        "ui.statusline.normal" = {
          fg = "base2";
          bg = "blue";
          modifiers = ["bold"];
        };
        "ui.statusline.insert" = {
          fg = "base2";
          bg = "green";
          modifiers = ["bold"];
        };
        "ui.statusline.select" = {
          fg = "base2";
          bg = "purple";
          modifiers = ["bold"];
        };
        palette = {
          red = "#fc618d";
          orange = "#fd9353";
          yellow = "#fce566";
          green = "#7bd88f";
          blue = "#5ad4e6";
          purple = "#948ae3";
          base0 = "#131313";
          base1 = "#191919";
          base2 = "#2a2428";
          base3 = "#363537";
          base4 = "#525053";
          base5 = "#69676c";
          base6 = "#8b888f";
          base7 = "#bab6c0";
          base8 = "#cccccc";
          base8x0c = "#2b2b2b";
        };
      };
    };
  };
}

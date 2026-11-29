let
  monokaiProSpectrum = rec {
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

    editor = {
      inherits = "monokai_pro";
      inherit palette;

      # rules where spectrum differs from monokai_pro
      "ui.virtual.whitespace" = "base4";
      "function.builtin" = {fg = "blue";};
      "error" = {
        fg = "red";
        modifiers = ["bold"];
      };

      # custom tweaks, transparent background and colored mode in the statusline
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
    };

    terminal = with palette; {
      background = base2;
      foreground = base8;
      accent = purple;

      normal = {
        black = base2;
        inherit red green yellow blue;
        magenta = purple;
        cyan = blue;
        white = base8;
      };

      bright = {
        black = base4;
        inherit red green yellow blue;
        magenta = purple;
        cyan = blue;
        white = base8;
      };
    };
  };
in {
  monokai-pro-spectrum = monokaiProSpectrum;
}

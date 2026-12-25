# renders ./templates with matugen at build time, the colors come from theme.wallpaper
# every template ends up as $out/<template name>, the modules using them link or read it
_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (config.theme) wallpaper matugen;

    templates = builtins.attrNames (builtins.readDir ./templates) |> lib.filter (name: !lib.hasPrefix "." name);

    # outputs point into $out, no post_hooks nor wallpaper so the build only writes files
    matugenConfig =
      ''
        [config]
      ''
      + lib.concatMapStrings (name: ''

        [templates.${builtins.toJSON name}]
        input_path = ${builtins.toJSON "${./templates}/${name}"}
        output_path = ${builtins.toJSON "${placeholder "out"}/${name}"}
      '')
      templates;

    # the candidates matugen extracts from the wallpaper, the one nearest to the hue wins
    pickSource = ''
      matugen image ${lib.escapeShellArg "${wallpaper}"} --show-source-colors \
        | awk -v target=${toString matugen.hue} -v min_chroma=${toString matugen.minChroma} -f ${./pick-source.awk}
    '';

    source =
      if matugen.source != null
      then lib.escapeShellArg matugen.source
      else "$(${pickSource})";
  in {
    options.theme.generated = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      default =
        pkgs.runCommand "matugen-theme" {
          nativeBuildInputs = [pkgs.matugen pkgs.gawk];
          inherit matugenConfig;
          passAsFile = ["matugenConfig"];
        } ''
          # matugen looks for its config and cache under home
          export HOME=$TMPDIR

          source=${source}
          echo "matugen source color: $source"

          mkdir -p $out
          echo "$source" > $out/source-color
          matugen color hex "$source" --config "$matugenConfigPath" --mode dark --quiet
        '';
      defaultText = lib.literalMD "the ./templates rendered from `theme.wallpaper`";
      description = ''
        the matugen templates rendered from the wallpaper, `''${config.theme.generated}/<template>`
        for each file in ./templates, plus `source-color` with the color they were generated from
      '';
    };
  };
}

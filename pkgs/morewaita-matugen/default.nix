# MoreWaita with the folders in another color. only the recolored places icons live here,
# everything else comes from the themes it inherits, which have to be installed too
{
  lib,
  runCommand,
  writeText,
  python3,
  adwaita-icon-theme,
  morewaita-icon-theme,
  # file with the folder color as #rrggbb, a file so a generated one needs no import from derivation
  colorFile ? writeText "folder-color" "#3584e4",
}: let
  name = "MoreWaita-matugen";
in
  runCommand "morewaita-matugen" {
    nativeBuildInputs = [python3];

    passthru = {
      themeName = name;
      inherited = [morewaita-icon-theme adwaita-icon-theme];
    };

    meta = {
      description = "MoreWaita with the folders in the color given";
      license = lib.licenses.gpl3Only;
      platforms = lib.platforms.linux;
    };
  } ''
    dir=$out/share/icons/${name}
    python3 ${./recolor.py} "$(cat ${colorFile})" $dir/scalable/places \
      ${adwaita-icon-theme}/share/icons/Adwaita/scalable/places \
      ${morewaita-icon-theme}/share/icons/MoreWaita/scalable/places

    cat > $dir/index.theme <<EOF
    [Icon Theme]
    Name=${name}
    Comment=MoreWaita with the folders in another color
    Inherits=MoreWaita,Adwaita,AdwaitaLegacy,hicolor
    Directories=scalable/places

    [scalable/places]
    Size=96
    Context=Places
    MinSize=16
    MaxSize=512
    Type=Scalable
    EOF
  ''

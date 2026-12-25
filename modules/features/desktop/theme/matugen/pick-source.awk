# reads the candidates `matugen image --show-source-colors` prints, one #rrggbb per line,
# and prints the one whose hue is nearest to `target` (degrees)
# hue and chroma come from the rgb hexcone (chroma = max - min, 0..1): grayish candidates,
# below `min_chroma`, have a meaningless hue so they only win if every candidate is grayish
# usage: awk -v target=280 -v min_chroma=0.05 -f pick-source.awk

function hexbyte(s) {
  return index("0123456789abcdef", substr(s, 1, 1)) * 16 - 16 + index("0123456789abcdef", substr(s, 2, 1)) - 1
}

function huedist(a, b, d) {
  d = a - b
  if (d < 0) d = -d
  return d > 180 ? 360 - d : d
}

tolower($1) ~ /^#[0-9a-f]{6}$/ {
  c = tolower($1)
  r = hexbyte(substr(c, 2)) / 255
  g = hexbyte(substr(c, 4)) / 255
  b = hexbyte(substr(c, 6)) / 255

  max = r > g ? (r > b ? r : b) : (g > b ? g : b)
  min = r < g ? (r < b ? r : b) : (g < b ? g : b)
  chroma = max - min

  if (chroma == 0) hue = 0
  else if (max == r) hue = 60 * ((g - b) / chroma)
  else if (max == g) hue = 60 * ((b - r) / chroma + 2)
  else hue = 60 * ((r - g) / chroma + 4)
  if (hue < 0) hue += 360

  d = huedist(hue, target)
  printf "%s hue %3d chroma %.3f distance %3d\n", c, hue, chroma, d > "/dev/stderr"

  # earlier candidates are more dominant, so ties keep them
  if (chroma >= min_chroma && (best == "" || d < bestd)) { best = c; bestd = d }
  if (any == "" || d < anyd) { any = c; anyd = d }
}

END {
  if (any == "") exit 1
  print best != "" ? best : any
}

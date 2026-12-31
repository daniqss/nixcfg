# zig template

a single executable with `run` and `test` steps, zig and a matching zls from
nixpkgs.

## run

```sh
cade allow        # or `nix develop`
zig build run -- ziggy
zig build test
nix build         # ./result/bin/zig_template, also runs the tests
nix fmt           # zig fmt and alejandra
```

## renaming

change `.name` in `build.zig.zon`, the exe name in `build.zig` and `pname` in
`flake.nix`, then set `.fingerprint` to `0x0`, `zig build` prints the new
one to paste back.

## pins

inputs are pinned by [tack](https://github.com/manic-systems/tack) in
`.tack/pins.toml`, `tack update` relocks them and `tack look` shows drift.
there's no `flake.lock`.

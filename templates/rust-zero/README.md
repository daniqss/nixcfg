# zero dependency rust template

std only. no crates, so it builds offline in seconds and `Cargo.lock` never
changes.

## run

```sh
cade allow        # or `nix develop`
cargo run -- -n 2 ferris
cargo run -- --help
cargo test
nix build         # ./result/bin/rust_zero
nix fmt           # rustfmt, alejandra and taplo
```

## layout

- `src/args.rs` a small hand rolled argument parser into an `Action`
- `src/error.rs` what `thiserror` would generate, `Display`, `Error` and `From` by hand
- `src/main.rs` runs the action, usage errors exit with 2 and print the usage

## toolchain

rustc, cargo, clippy and rust-analyzer come from nixpkgs, rustfmt is nightly
from fenix for the unstable options in `rustfmt.toml`.

## pins

inputs are pinned by [tack](https://github.com/manic-systems/tack) in
`.tack/pins.toml`, `tack update` relocks them and `tack look` shows drift.
there's no `flake.lock`.

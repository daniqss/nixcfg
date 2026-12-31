# rust template

lib + bin crate with a `thiserror` error module and a prelude.

## run

```sh
cade allow        # or `nix develop`
cargo run
cargo test
nix build         # ./result/bin/rust_template
nix fmt           # rustfmt, alejandra and taplo
```

## layout

- `src/main.rs` thin wrapper around `rust_template::run`
- `src/lib.rs` the actual code, testable without spawning the binary
- `src/error.rs` the crate's `Error`, add a variant per failure
- `src/prelude.rs` `Error` and `Result<T>`, `use crate::prelude::*` everywhere

## toolchain

rustc, cargo, clippy and rust-analyzer come from nixpkgs, rustfmt is nightly
from fenix for the unstable options in `rustfmt.toml`.

## pins

inputs are pinned by [tack](https://github.com/manic-systems/tack) in
`.tack/pins.toml`, `tack update` relocks them and `tack look` shows drift.
there's no `flake.lock`. after renaming the crate in `Cargo.toml` run
`cargo generate-lockfile` so `nix build` sees the new `Cargo.lock`.

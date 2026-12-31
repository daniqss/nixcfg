# fastapi template with astral toolkit

## run

```sh
cade allow        # or `nix develop`
uv sync
uv run fastapi dev
nix fmt           # ruff, alejandra and taplo
```

uv uses the python from the dev shell (`UV_PYTHON`) and never downloads its own.

## features

- ruff lints and formats the code when saving (vscode)
- ty checks types (when they're defined, e.g. `def func() -> int` and `x: int = func()`)
- fastapi
  - with health check endpoint at `http://127.0.0.1:8000/health`
  - openapi docs at `http://127.0.0.1:8000/docs`

## pins

inputs are pinned by [tack](https://github.com/manic-systems/tack) in
`.tack/pins.toml`, `tack update` relocks them and `tack look` shows drift.
there's no `flake.lock`. python dependencies are locked by uv in `uv.lock`,
`uv lock --upgrade` updates them.

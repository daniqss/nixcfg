# TODO

## misc
- [ ] host a twitter free client, nitter or teapot or something
- [x] get out of special with mouse click
- [x] workspace/monitor rule to make that non foucs monitor to have a out gap of 12 px
- [x] separate repository for mandra
- [x] better minecraft instances (option per instance instead of ugly string array)
- [x] steam with protontricks and proton-ge-bin

## getting maniaced
- [x] use tack, with different groups of inputs, core, infra, terminal, editors, desktop, misc
- [x] use hyprland main from flake (per-corner rounding, whole-monitor border gradients)
- [ ] merging borders when gaps are 0, hyprwm/Hyprland#16960 still open
- [x] use cade instead of direnv
- [x] switch to nushell with https://github.com/manic-systems/inshellah
- [x] ncro in front of every binary cache
- [x] nixos-core for activation, xdg-utils.nu on desktops
- [x] rom for nix build/run/develop/shell, nib as nix lsp
- [ ] ncro mesh between hosts over tailscale
- [ ] pin nixos-core to a tag once there is one newer than v1.0.1
- [ ] try circus (manic nix ci) on bondsmith with forgejo, plus an x86 agent on stoneward

## templates
- [x] update rust one, with various templates
- [x] basic zig one
- [x] laravel rust (rust-web), zero dependencies rust (rust-zero), basic clap and errors (rust-cli)
- [x] dependabot that updates dependencies and flakes for main and for templates (.github/workflows/update.yml, untested on CI)
- [ ] sqlx/postgres variant of rust-web

## nixos containers for services
- [x] with separated dependencies, eg postgres in immich not conflicting with nothing
> see https://www.youtube.com/watch?v=zCzQ88aXV4g dreams of code nixos vps

## documentation
- [ ] update readme
- [ ] documentation with astro, docusaurus or svelte or something extracting options documentation from nix using https://github.com/feel-co/ndg

## tangled
- [ ] self host knot and ci??
- [ ] tranquill pds??
- [ ] use jujutsu
- [ ] github mirrors


# build, shell, develop, run, eval and flake check go through rom, the rest straight to nix
# `^nix` skips it
@complete external
def --wrapped nix [...args: string] {
  let sub = $args | get 0? | default ""
  let rest = $args | skip 1
  if $sub in [build shell develop] {
    # rom takes the installables and nix flags after `--`
    ^rom $sub -- ...$rest
  } else if $sub in [run eval] or ($sub == "flake" and ($rest | get 0?) == "check") {
    ^rom ...$args
  } else {
    ^nix ...$args
  }
}

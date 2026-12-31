{
  description = "one configuration to rule them all";

  # inputs are pinned by tack, grouped in ./.tack/pins.toml
  # `tack update [group|pin]` relocks them, `tack look` shows upstream drift
  outputs = {self, ...} @ args: let
    inputs =
      (import ./.tack {
        overrides = args.tackOverrides or {};
        flakeInputs = args;
      })
      // {inherit self;};
  in
    inputs.flake-parts.lib.mkFlake {inherit inputs;} (inputs.import-tree ./modules);
}

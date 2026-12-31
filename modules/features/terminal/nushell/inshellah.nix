{inputs, ...}: {
  flake.modules.nixos.default = {
    pkgs,
    config,
    lib,
    ...
  }: {
    imports = [inputs.inshellah.nixosModules.default];

    programs.inshellah = {
      enable = lib.mkDefault config.programs.nushell.enable;
      package = inputs.inshellah.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };
  };

  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inshellah = inputs.inshellah.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    config = lib.mkIf config.terminal.shell.nushell.enable {
      # the system index misses home-manager packages, reindexed only when the profile changes
      home.activation.inshellahIndex = lib.hm.dag.entryAfter ["writeBoundary" "installPackages"] ''
        profile=$(readlink -f ${config.home.profileDirectory})
        cache="''${XDG_CACHE_HOME:-$HOME/.cache}/inshellah"

        if [[ -d $profile/bin && $(cat "$cache/.home-profile" 2>/dev/null) != "$profile" ]]; then
          if run env PATH="${config.programs.nushell.package}/bin:$PATH" \
            ${lib.getExe inshellah} index "$profile" --dir "$cache" > /dev/null; then
            [[ -v DRY_RUN ]] || echo "$profile" > "$cache/.home-profile"
          else
            warnEcho "inshellah failed to index $profile"
          fi
        fi
      '';

      home.packages = lib.mkIf (!config.platform.isNixOS) [inshellah];
      programs.nushell.extraConfig = lib.mkIf (!config.platform.isNixOS) (
        lib.mkAfter "source ${inputs.inshellah}/nix/inshellah-completer.nu"
      );
    };
  };
}

{self, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf;
    cfg = config.terminal.shell.nushell;
  in {
    options.terminal.shell.nushell.enable = self.lib.mkProgramEnableOption config.terminal.shell "nushell";

    config = mkIf cfg.enable {
      programs.nushell = {
        inherit (cfg) enable;

        package = pkgs.nushell;

        # as the login shell nothing sources /etc/profile or hm-session-vars.sh before it,
        # so env.nu loads the nixos environment and home.sessionVariables itself
        loadSessionVariables = true;

        shellAliases = let
          eza = "${pkgs.eza}/bin/eza --icons auto";
          bat = "${pkgs.bat}/bin/bat";
        in {
          ls = "${eza}";
          la = "${eza} -a";
          ll = "${eza} --header --git -t=mod --time-style=long-iso -l";
          lla = "${eza} --header --git -t=mod --time-style=long-iso -la";
          ts = "${eza} --tree --level=2";
          tsa = "${eza} --tree --level=2 -a";
          tl = "${eza} --tree --level=2 --header -t=mod --time-style=long-iso -l";
          tla = "${eza} --tree --level=2 --header -t=mod --time-style=long-iso -la";
          treee = "${eza} --tree";

          grep = "^grep --color=auto";
          cat = "${bat} --paging=never --plain";
          catp = "${bat} --paging=never";
          cls = "clear";

          gitgraph = "^git log --graph --decorate --all --pretty=format:'%C(auto)%h%d %C(#888888)(%an; %ar)%Creset %s'";
        };

        extraEnv = ''
          $env.NU_GIT_BIN = "${lib.getExe pkgs.git}"

          # provide the PATH for nix packages in non nixos distros
          ${lib.optionalString (!config.platform.isNixOS) ''
            $env.PATH = (
              $env.PATH
              | prepend [
                  "${config.home.profileDirectory}/bin"
                  "/nix/var/nix/profiles/default/bin"
                ]
              | append [
                  "/usr/local/sbin"
                  "/usr/local/bin"
                  "/usr/sbin"
                  "/usr/bin"
                  "/sbin"
                  "/bin"
                ]
              | uniq
            )
          ''}

          ${builtins.readFile ./prompt.nu}
        '';

        # shell config, same split as above
        extraConfig = ''
          $env.NU_CODIUM_BIN = "${lib.getExe' pkgs.vscodium "codium"}"

          ${builtins.readFile ./config.nu}
        '';
      };

      programs.eza.enableNushellIntegration = true;
      programs.lazygit.enableNushellIntegration = true;
      # inshellah owns the external completer, carapace would set it again
      programs.carapace.enableNushellIntegration = false;
    };
  };
}

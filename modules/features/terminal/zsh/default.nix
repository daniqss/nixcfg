_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    cfg = config.terminal.shell.zsh;
  in {
    options.terminal.shell.zsh.enable =
      lib.mkEnableOption "zsh"
      // {
        default = config.terminal.shell.enable && lib.getName config.terminal.shell.default == "zsh";
        defaultText = lib.literalMD "whether zsh is the group default";
      };

    config = lib.mkIf cfg.enable {
      programs.zsh = {
        inherit (cfg) enable;

        # on a foreign distro the shell comes from the distro packages
        package =
          if config.platform.isNixOS
          then pkgs.zsh
          else null;

        autocd = true;
        enableCompletion = true;
        # skip the slow compaudit unless the dump is older than 5 days
        completionInit = ''
          autoload -U compinit
          _dump=(''${ZDOTDIR:-$HOME}/.zcompdump(N.md+5))
          if (( $#_dump )); then compinit && touch $_dump; else compinit -C; fi
          unset _dump
        '';
        syntaxHighlighting.enable = true;
        autosuggestion.enable = true;

        shellAliases = let
          eza = "${pkgs.eza}/bin/eza --icons auto";
        in {
          ls = "${eza}";
          la = "${eza} -a";
          ll = "${eza} --header --git -t=mod --time-style=long-iso -l";
          lla = "${eza} --header --git -t=mod --time-style=long-iso -la";
          ts = "${eza} --tree --level=2";
          tsa = "${eza} --tree --level=2";
          tl = "${eza} --tree --level=2 --header -t=mod --time-style=long-iso -l";
          tla = "${pkgs.eza}/bin/eza --tree --level=2 --header -t=mod --time-style=long-iso -la";
          treee = "${pkgs.eza}/bin/eza --tree";

          grep = "grep --color=auto";
          cat = "${pkgs.bat}/bin/bat --paging=never --plain";
          catp = "${pkgs.bat}/bin/bat --paging=never";
          cls = "clear";

          gitgraph = "git log --graph --decorate --all --pretty=format:'%C(auto)%h%d %C(#888888)(%an; %ar)%Creset %s'";
        };

        initContent = ''
          compdef eza=ls

          ${lib.optionalString true ''
            code() {
              ${lib.getExe' pkgs.vscodium "codium"} "$@" > /dev/null 2>&1
            }
          ''}

          bindkey "^[[1;5C" forward-word
          bindkey "^[[1;5D" backward-word
          bindkey "\033[1~" beginning-of-line
          bindkey "\033[4~" end-of-line
          bindkey "^H" backward-kill-word
          bindkey "\e\r" forward-char

          __PROMPT_GIT_BIN="${lib.getExe pkgs.git}"
          ${builtins.readFile ./prompt.zsh}
        '';
      };
    };
  };
}

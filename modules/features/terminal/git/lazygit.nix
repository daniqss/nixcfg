_: {
  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: {
    config = lib.mkIf config.terminal.enable {
      programs.lazygit = {
        enable = true;

        settings = {
          # lazygit has no mitos preset: helix-likes open file:line, nvim takes +line
          os = let
            editor = config.home.sessionVariables.EDITOR or "vi";
            atLine =
              if editor == "nvim"
              then "${editor} +{{line}} -- {{filename}}"
              else "${editor} -- {{filename}}:{{line}}";
          in {
            edit = "${editor} -- {{filename}}";
            editAtLine = atLine;
            editAtLineAndWait = atLine;
            suspend = true;
          };

          keybinding = {
            files = {
              commitChanges = "C";
              commitChangesWithEditor = "c";
            };
            universal.push = "<disabled>";
            branches.pushTag = "<disabled>";
          };

          gui = {
            nerdFontsVersion = "3";
            showRandomTip = false;
          };

          git = {
            autoFetch = true;
            overrideGpg = true;
          };

          disableStartupPopups = true;
          promptToReturnFromSubprocess = false;
        };
      };
    };
  };
}

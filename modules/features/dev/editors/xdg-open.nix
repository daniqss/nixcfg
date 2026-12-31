_: {
  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: let
    mimeTypes = [
      "text/plain"
      "text/markdown"
      "text/x-log"
      "text/x-csrc"
      "text/x-chdr"
      "text/x-c++src"
      "text/x-c++hdr"
      "text/x-python"
      "text/x-rust"
      "text/x-go"
      "text/x-java"
      "text/x-lua"
      "text/x-nix"
      "text/x-zig"
      "text/x-makefile"
      "text/css"
      "text/javascript"
      "application/javascript"
      "application/x-shellscript"
      "application/json"
      "application/toml"
      "application/yaml"
      "application/xml"
    ];
  in {
    # xdg-utils.nu hands Terminal=true entries to xdg-terminal, which only takes one argument
    config = lib.mkIf (config.xdg.terminal-exec.enable && config.home.sessionVariables ? EDITOR) {
      xdg.desktopEntries.editor = {
        name = "Editor";
        exec = "${lib.getExe config.xdg.terminal-exec.package} ${config.home.sessionVariables.EDITOR} %F";
        terminal = false;
        noDisplay = true;
        mimeType = mimeTypes;
      };

      xdg.mimeApps = {
        enable = true;
        defaultApplications = lib.genAttrs mimeTypes (_: "editor.desktop");
      };
    };
  };
}

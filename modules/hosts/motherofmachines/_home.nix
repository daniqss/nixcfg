# only terminal stuff for the admin, helix instead of mitos so nothing gets compiled here
_: {
  terminal.enable = true;

  dev = {
    enable = true;

    editors = {
      default = "hx";
      helix.enable = true;
      mitos.enable = false;
    };

    agents.claude.enable = false;
  };
}

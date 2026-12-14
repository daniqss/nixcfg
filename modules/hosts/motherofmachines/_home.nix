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

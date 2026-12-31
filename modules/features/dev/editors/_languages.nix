# languages.toml shared by helix and mitos (mitos keeps helix's setting names there)
{
  pkgs,
  nib,
}: {
  language-server = {
    nib = {
      command = "${nib}/bin/nib";
      args = ["lsp"];
    };
    clangd.command = "${pkgs.clang-tools}/bin/clangd";
    zls.command = "${pkgs.zls}/bin/zls";
    ty = {
      command = "uv";
      args = ["run" "ty" "server"];
    };
    ruff = {
      command = "uv";
      args = ["run" "ruff" "server"];
    };
  };

  language = [
    {
      name = "nix";
      auto-format = true;
      language-servers = ["nib"];
      formatter = {
        command = "${pkgs.alejandra}/bin/alejandra";
      };
    }
    {
      name = "rust";
      auto-format = true;
    }
    {
      name = "c";
      auto-format = true;
      language-servers = ["clangd"];
      formatter = {
        command = "${pkgs.clang-tools}/bin/clang-format";
      };
    }
    {
      name = "cpp";
      auto-format = true;
      language-servers = ["clangd"];
      formatter = {
        command = "${pkgs.clang-tools}/bin/clang-format";
      };
    }
    {
      name = "zig";
      auto-format = true;
      language-servers = ["zls"];
      formatter = {
        command = "${pkgs.zig}/bin/zig";
        args = ["fmt" "--stdin"];
      };
    }
    {
      name = "python";
      auto-format = true;

      # to use python syntax highlighting with waf, wscript, ...
      file-types = [
        "py"
        "pyi"
        "py3"
        "pyw"
        "ptl"
        "rpy"
        "cpy"
        "ipy"
        "pyt"
        {glob = ".python_history";}
        {glob = ".pythonstartup";}
        {glob = ".pythonrc";}
        {glob = "*SConstruct";}
        {glob = "*SConscript";}
        {glob = "*sconstruct";}
        {glob = "wscript";}
        {glob = "waf";}
      ];
      language-servers = ["ty" "ruff"];
      formatter = {
        command = "uv";
        args = ["run" "ruff" "format" "-"];
      };
    }
    {
      name = "rst";
      soft-wrap.enable = true;
    }
  ];
}

_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    options.dev.editors.vscode.enable = lib.mkEnableOption "enable vscode editor";

    config = lib.mkIf config.dev.editors.vscode.enable {
      programs.vscodium = {
        enable = true;
        package = pkgs.vscodium;

        profiles.default.extensions = with pkgs.vscode-extensions;
          [
            # theming
            pkief.material-icon-theme
            zhuangtongfa.material-theme

            vscodevim.vim

            # linters and formatters
            esbenp.prettier-vscode

            # langs
            jnoortheen.nix-ide
            attilabuti.brainfuck-syntax
            ms-vscode.cpptools
            ms-vscode.cpptools-extension-pack
            ms-vscode.cmake-tools
            llvm-vs-code-extensions.vscode-clangd
            ms-vscode.makefile-tools
            ms-azuretools.vscode-docker
            dbaeumer.vscode-eslint
            biomejs.biome
            tamasfe.even-better-toml
            github.vscode-github-actions
            gleam.gleam
            golang.go
            daohong-emilio.yash
            vadimcn.vscode-lldb
            ms-toolsai.jupyter
            ms-toolsai.vscode-jupyter-cell-tags
            ms-toolsai.jupyter-renderers
            ms-toolsai.jupyter-keymap
            ms-toolsai.vscode-jupyter-slideshow
            ziglang.vscode-zig

            charliermarsh.ruff

            ms-vscode-remote.remote-ssh

            mechatroner.rainbow-csv
            bradlc.vscode-tailwindcss

            rust-lang.rust-analyzer
            tauri-apps.tauri-vscode

            # latex
            james-yu.latex-workshop
            myriad-dreamin.tinymist

            bradlc.vscode-tailwindcss

            # no mkhl.direnv, cade replaces direnv. launched from a shell, codium inherits its env
          ]
          ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
            # nixpkgs hash for astro-vscode is outdated, override with the current one
            {
              name = "astro-vscode";
              publisher = "astro-build";
              version = "2.17.4";
              sha256 = "sha256-C8cmyXhqitqt5SQEJpMnMpJFurbvlRpxeHozs1d0hqE=";
            }
            {
              name = "qt-qml";
              publisher = "TheQtCompany";
              version = "1.7.0";
              sha256 = "sha256-QjfvZIcE4LcJU93YiYN/zykEluHtR7zVOwYiPL0k+cQ=";
            }
            {
              name = "qt-core";
              publisher = "TheQtCompany";
              version = "1.7.0";
              sha256 = "sha256-2413vMpvxSYBKpaD14sMgI92W8NtCYa/sJ7PZO62WfY=";
            }
            {
              name = "qml-format";
              publisher = "delgan";
              version = "1.1.0";
              sha256 = "sha256-QOovj9loSWAgaBCwW3HBPD/Wr7GwVppSRcCJ4R5X/as=";
            }
            {
              name = "ty";
              publisher = "astral-sh";
              version = "2025.43.12620731";
              sha256 = "sha256-XgBzwebFnhWZfZ914w1ppEtO4qZeOy+qRSCbmEQOP7k=";
            }
            {
              name = "vscode-nushell-lang";
              publisher = "TheNuProjectContributors";
              version = "2.0.6";
              sha256 = "sha256-4nsGJnyLuo7IH7BBkl64fA9kMXBzneni/1MmunFkXWQ=";
            }
            {
              name = "better-git-line-blame";
              publisher = "mk12";
              version = "0.2.15";
              sha256 = "sha256-KpCvOayx9vp0U9pL5OCQj9wEDC4anE3mx64Q2o6DBlg=";
            }
          ];
      };
      xdg.configFile."VSCodium/User/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${config.nixcfg.flakeDir}/modules/features/dev/editors/settings.json";
    };
  };
}

{ self, nixpkgs }:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.nvim-config;
  inherit (pkgs.stdenv.hostPlatform) system;
  flakePkgs = nixpkgs.legacyPackages.${system};
  restorePlugins = pkgs.writeShellApplication {
    name = "nvim-restore-plugins";
    runtimeInputs = [
      cfg.package
      pkgs.git
    ];
    runtimeEnv = {
      LOCKFILE = "${./lua/plugins/lazy-lock.json}";
      PROFILE_BIN = "${config.home.profileDirectory}/bin";
    };
    text = builtins.readFile ./scripts/restore-plugins.sh;
  };
in

{
  options.programs.nvim-config.package = lib.mkPackageOption self.packages.${system} "neovim" {
    default = "default";
    pkgsText = "nvim.packages.\${pkgs.stdenv.hostPlatform.system}";
  };

  config = {
    home.packages = with pkgs; [
      cfg.package

      # language servers
      astro-language-server
      bash-language-server
      lua-language-server
      typescript-language-server
      vscode-langservers-extracted # css-lsp, html-lsp, json-lsp, eslint-lsp
      dockerfile-language-server
      elixir-ls
      gopls
      pyright
      helm-ls
      hyprls
      intelephense
      nixd
      jinja-lsp
      prisma-language-server
      rust-analyzer
      tailwindcss-language-server
      terraform-ls
      texlab
      tinymist
      vue-language-server
      yaml-language-server
      marksman
      clang-tools

      # formatters
      black
      biome
      isort
      prettier
      prettierd
      phpPackages.php-cs-fixer
      shellharden
      shfmt
      stylelint
      flakePkgs.stylua
      yamlfmt

      # treesitter
      tree-sitter

      # linters and tools
      shellcheck
      markdownlint-cli
      tflint
      yamllint
      bibtex-tidy
      jq
      nixfmt
    ];

    xdg.configFile."nvim" = {
      source = ./.;
      onChange = "run ${lib.getExe restorePlugins}";
    };
  };
}

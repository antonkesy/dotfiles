{ pkgs, config, ... }:
let
  liveCheckout = config.lib.file.mkOutOfStoreSymlink "${config.ak.dotfilesDir}/home/.config/nvim";
in
{
  home.packages = with pkgs; [
    # compilers, rg, fd and node for plugins come from development.nix and terminal.nix
    neovim
    gettext
    tree-sitter

    # LSPs/tools for nvim; on PATH so mason skips them (lua/plugins/lsp-nix.lua)
    # clangd, ruff, stylua, shellcheck come from development.nix/terminal.nix
    # rustup's rust-analyzer proxy owns the plain name (and its component misses libz under nix)
    (writeShellScriptBin "rust-analyzer-nix" ''exec ${rust-analyzer}/bin/rust-analyzer "$@"'')
    lua-language-server
    bash-language-server
    shfmt
    pyright
    jdt-language-server
    neocmakelsp
    nixd
    marksman
    markdownlint-cli2
    yaml-language-server
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  xdg.configFile."nvim".source = liveCheckout;
}

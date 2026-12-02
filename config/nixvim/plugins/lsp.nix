{
  enable = true;

  keymaps = {
    lspBuf = {
      gd = "definition";
      gi = "implementation";
      rn = "rename";
    };
  };

  servers = {
    # JSON and JSON Schema
    jsonls.enable = true;

    # Solidity; reuse the existing npm-installed server.
    solidity_ls_nomicfoundation = {
      enable = true;
      package = null;
    };

    # nix
    nil_ls.enable = true;

    # ts
    ts_ls.enable = true;

    # rust
    rust_analyzer = {
      installRustc = false;
      enable = true;
      installCargo = false;
    };

    # python
    pyright.enable = true;
  };
}

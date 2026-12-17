{
  config,
  pkgs,
  ...
}: let
  src = pkgs.fetchFromGitHub {
    owner = "brickpop";
    repo = "yolopod";
    rev = "4161605b71e0c2b3fb043446476285f23b30ef6c";
    hash = "sha256-YYP82b1jYk3wgB/wZ6It+9kNqpHilABV5r3ppX5DT9I=";
  };

  # Mount only the portable mappings so edits don't require an image rebuild.
  keymaps = import ../nixvim/shared-keymaps.nix;
  initLua = pkgs.writeText "init.lua" ''
    vim.g.mapleader = ${builtins.toJSON config.programs.nixvim.globals.mapleader}
    vim.opt.wrap = true
    vim.opt.linebreak = true
    for _, m in ipairs(vim.json.decode([==[${builtins.toJSON keymaps}]==])) do
      vim.api.nvim_set_keymap(m.mode, m.key, m.action, m.options)
    end
  '';
in {
  home.file.".local/bin/pcodex" = {
    # Persist Yolopod's Codex state independently of the host.
    source = pkgs.runCommand "pcodex" {} ''
      substitute ${src}/pcodex "$out" \
        --replace-fail 'harness_before() { mkdir -p "$HOME/.codex"; }' 'harness_before() { :; }' \
        --replace-fail 'harness_mounts() { volume "$HOME/.codex" /home/node/.codex; }' \
          'harness_mounts() {
            volume yolopod-codex /home/node/.codex
            volume "${initLua}" /home/node/.config/nvim/init.lua ro
          }'
      chmod +x "$out"
    '';
    executable = true;
  };

  xdg.dataFile."yolopod".source = pkgs.applyPatches {
    inherit src;
    postPatch = ''
      substituteInPlace Containerfile \
        --replace-fail '      nano ' '      neovim ' \
        --replace-fail 'EDITOR=nano' 'EDITOR=nvim VISUAL=nvim'
    '';
  };
}

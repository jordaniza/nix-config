{
  config,
  pkgs,
  ...
}: {
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestion.enable = true;
    envExtra = ''
      setopt no_global_rcs
    '';
    syntaxHighlighting.enable = true;
    plugins = [
      {
        name = "vi-mode";
        src = pkgs.zsh-vi-mode;
        file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
      }
    ];

    shellAliases = {
      cd = "z";
      cq = "${config.home.homeDirectory}/.local/bin/cq";
      cat = "${config.home.homeDirectory}/.local/bin/bat-or-glow";
      close-meet = "${config.home.homeDirectory}/.local/bin/close-meet";
      kitty-rename = "${config.home.homeDirectory}/.local/bin/kitty-rename";
      ssh-dt = "kitty +kitten ssh jordan@dt";
      ssh-local = "kitten ssh jordan@192.168.1.238";
      whatsapp = "zapzap";
      lf = "lfcd";
      rm = "echo '[INFO]: using trash-cli to remove files\n' && trash";
      vim = "nvim";
      reload = "source ~/.zshrc";
      rl = "reload";
      nixup = "sudo nixos-rebuild switch --flake ~/.nix#default --impure && reload";
      nu = "nixup";
      wisprup = "wispup";
      wu = "wispup";
      wkill = "pkill -TERM -u $UID -o -x 'Wispr Flow'";
      yolo = "PCODEX_NO_YOLO=1 ${config.home.homeDirectory}/.local/bin/pcodex";
      "yolo!" = "PCODEX_NO_YOLO=0 ${config.home.homeDirectory}/.local/bin/pcodex";
      clearswap = "rm -rf ~/.local/state/nvim/swap/*";
      # forge commands
      ft = "forge test";
      fs = "forge script";
      fb = "forge build";
      # git commands
      gst = "git status";
      gsw = "git switch";
      gchb = "git checkout -b";
      ga = "git add";
      gaa = "git add .";
      gc = "git commit -m";
      gpsho = "git push origin";
      gpsh = "git push";
      gpllo = "git pull origin";
      gpll = "git pull";
      gbr = "git branch";
      gbrr = ''git branch | grep \* '';
      x = "exit";

      # print last llm log in nicely formatted markdown
      lll = "llm logs -r | cat --language=markdown";
      llt = "llm -t clarity";

      # vpn
      vpn = "mullvad";
      vpnc = "mullvad connect";
      vpnset = "mullvad relay set location";
      vpnd = "mullvad disconnect";
    };

    initContent = pkgs.lib.mkMerge [
      (pkgs.lib.mkBefore ''
        function zvm_config() {
          ZVM_READKEY_ENGINE=$ZVM_READKEY_ENGINE_ZLE
        }
      '')
      ''

               bindkey '^I' autosuggest-accept
               unset SSH_ASKPASS
               export PATH="${config.home.homeDirectory}/.npm-packages/bin:${pkgs.nodejs}/bin:$PATH";
               export NODE_PATH="${config.home.homeDirectory}/.npm-packages/lib/node_modules";
               export EDITOR="nvim";
               export VISUAL="nvim";
               export ZSH_AUTOSUGGEST_HISTORY_IGNORE="?(#c100,)";
        export BROWSER=brave

               lfcd () {
                 cd "$(command lf -print-last-dir "$@")"
               }

               git_prompt_info() {
                 if git rev-parse --is-inside-work-tree &>/dev/null; then
                   local branch_name
                   branch_name=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
                   echo " ${"$"}branch_name "
                 fi
               }

               git_segment=""

               precmd() {
                 git_segment="$(git_prompt_info)"
               }

               cl() { cat "$@" | wl-copy; }

               setopt PROMPT_SUBST

               PROMPT=$'%n@%m %~ %{\033[38;5;245m%}'"${"$"}"'{git_segment}'$'%{\033[0m%}->> '
               if [[ -n "$SSH_CONNECTION" ]]; then
                 PROMPT="(ssh) ${"$"}{PROMPT}"
               fi

               zvm_after_init_commands+=('bindkey -M viins "gf" zvm_exit_insert_mode')

      ''
    ];
  };
}

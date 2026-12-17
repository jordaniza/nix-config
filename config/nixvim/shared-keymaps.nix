[
  # general
  {
    mode = "n";
    key = "<leader>q";
    action = "<cmd>wq<CR>";
    options = {
      noremap = true;
      silent = true;
      desc = "Save and quit";
    };
  }

  {
    mode = "n";
    key = "<leader>Q";
    action = "<cmd>qa!<CR>";
    options = {
      noremap = true;
      silent = true;
      desc = "Force Quit all windows";
    };
  }

  {
    mode = "i";
    key = "gf";
    action = "<Esc>";
    options = {
      noremap = true;
      silent = true;
      desc = "Go from insert to normal mode";
    };
  }

  {
    mode = "n";
    key = "<C-l>";
    action = "<C-w>l";
    options = {
      noremap = true;
      silent = true;
      desc = "Move to right split";
    };
  }

  {
    mode = "n";
    key = "<C-h>";
    action = "<C-w>h";
    options = {
      noremap = true;
      silent = true;
      desc = "Move to left split";
    };
  }
  #
  # clear highlight with leader /
  {
    mode = "n";
    key = "<leader>/";
    action = ":nohlsearch<CR>";
    options = {
      noremap = true;
      silent = true;
      desc = "Clear search highlight";
    };
  }
  {
    mode = "n";
    key = "j";
    action = "gj";
    options = {
      noremap = true;
      silent = true;
    };
  }
  {
    mode = "n";
    key = "k";
    action = "gk";
    options = {
      noremap = true;
      silent = true;
    };
  }

  {
    mode = "n";
    key = "<C-x>";
    action = ":bp\|bd #<CR>";
    options = {
      noremap = true;
      silent = true;
      desc = "Close current buffer";
    };
  }

  # ctrl s save
  {
    mode = "n";
    key = "<C-s>";
    action = ":w<CR>";
    options = {
      noremap = true;
      silent = true;
      desc = "Save file";
    };
  }

  {
    mode = "i";
    key = "<C-s>";
    action = "<Esc>:w<CR>a";
    options = {
      noremap = true;
      silent = true;
      desc = "Save file";
    };
  }

  {
    mode = "v";
    key = "<C-s>";
    action = "<Esc>:w<CR>";
    options = {
      noremap = true;
      silent = true;
      desc = "Save file";
    };
  }

  {
    mode = "n";
    key = "<leader>b";
    action = "^";
    options = {
      noremap = true;
      silent = true;
      desc = "Go to beginning of line";
    };
  }

  {
    mode = "n";
    key = "<leader>e";
    action = "$";
    options = {
      noremap = true;
      silent = true;
      desc = "Go to end of line";
    };
  }
]

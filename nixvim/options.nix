{
  globals = {
    mapleader = " ";
    completion_trigger_character = ".";

    # 使わない標準プラグインを読ませない
    loaded_gzip = 1;
    loaded_matchit = 1;
    loaded_matchparen = 1;
    loaded_netrw = 1;
    loaded_netrwPlugin = 1;
    loaded_tar = 1;
    loaded_tarPlugin = 1;
    loaded_2html_plugin = 1;
    loaded_tutor_mode_plugin = 1;
    loaded_zip = 1;
    loaded_zipPlugin = 1;
  };

  opts = {
    backup = true;
    backupdir.__raw = ''vim.fn.stdpath("cache") .. "/.vim_backup"'';
    swapfile = false;
    writebackup = true;
    autoread = true;
    hidden = true;
    mouse = "a";
    clipboard = "unnamedplus";

    wrap = false;
    number = true;
    relativenumber = true;
    cursorline = true;
    virtualedit = "onemore";
    visualbell = true;
    errorbells = false;
    showmatch = true;
    smoothscroll = true;

    fileencoding = "utf-8";
    tabstop = 2;
    softtabstop = 2;
    shiftwidth = 2;
    expandtab = true;
    autoindent = true;
    smartindent = true;
    backspace = [
      "indent"
      "eol"
      "start"
    ];

    ignorecase = true;
    smartcase = true;
    incsearch = true;
    hlsearch = true;
    wrapscan = true;
    wildmode = "list:longest";

    undolevels = 1000;
    history = 1000;
    scrolloff = 4;

    list = true;
    listchars = {
      tab = "▸▹┊";
      trail = "▫";
      nbsp = "␣";
      extends = "❯";
      precedes = "❮";
    };

    pumblend = 10;
    laststatus = 0;
    cmdheight = 0;

    # 挿入中は元の文字に戻る
    conceallevel = 2;
    concealcursor = "";

    foldexpr = "v:lua.vim.treesitter.foldexpr()";
    foldlevel = 99;
    foldmethod = "expr";
    formatexpr = "v:lua.require'conform'.formatexpr()";
  };

  # 既定値に足し引きするもの．opts は丸ごと置き換えてしまう
  extraConfigLuaPre = ''
    vim.opt.shortmess:append("I")
    vim.opt.nrformats:remove({ "unsigned", "octal" })

    -- dotfiles に置かない設定は ~/.config/nvim-local に重ねる（無ければ何もしない）．
    -- lsp/ after/ ftplugin/ は runtimepath 経由でマージされる
    local overlay = vim.fn.expand("~/.config/nvim-local")
    if vim.uv.fs_stat(overlay) then
      vim.opt.runtimepath:append({ overlay, overlay .. "/after" })
    end

    require("dotfiles.colorscheme").setup()
  '';
}

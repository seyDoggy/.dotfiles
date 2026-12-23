-- Leader keys (must be set before loading plugins)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Shared options (terminal Neovim and vscode-neovim)
local opt = vim.opt
opt.hidden = true
opt.autoread = true
opt.number = true
opt.relativenumber = true
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true
opt.colorcolumn = "80"
opt.scrolloff = 4

opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

if not vim.g.vscode then
  opt.termguicolors = true
end

-- Shared keymaps
vim.keymap.set("n", "<C-o>", "o<Esc>", { desc = "Insert blank line below" })
vim.keymap.set("x", "p", '"_dP', { desc = "Paste without overwriting yank register" })
vim.keymap.set("n", "<leader>r", "<cmd>setlocal wrap linebreak nolist<cr>", { desc = "Enable soft wrap" })
vim.keymap.set("n", "<leader>R", "<cmd>setlocal nowrap<cr>", { desc = "Disable wrap" })

-- Shared autocmds
local indent_group = vim.api.nvim_create_augroup("dotfiles_indent", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = indent_group,
  pattern = { "css", "scss", "html", "javascript", "typescript", "json", "yaml", "lua" },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.expandtab = true
  end,
})

local checktime_group = vim.api.nvim_create_augroup("dotfiles_checktime", { clear = true })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  group = checktime_group,
  callback = function()
    if vim.fn.mode() ~= "c" then
      vim.cmd("silent! checktime")
    end
  end,
})

local restore_cursor_group = vim.api.nvim_create_augroup("dotfiles_restore_cursor", { clear = true })
vim.api.nvim_create_autocmd("BufReadPost", {
  group = restore_cursor_group,
  callback = function(args)
    local ft = vim.bo[args.buf].filetype
    if ft == "gitcommit" or ft == "gitrebase" then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lcount = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] >= 1 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Plugin management via lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local fs_stat = (vim.uv or vim.loop).fs_stat

if not vim.g.vscode and not fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end

if fs_stat(lazypath) then
  vim.opt.rtp:prepend(lazypath)

  require("lazy").setup({
    -- Loaded in both terminal Neovim and VS Code
    {
      "kylechui/nvim-surround",
      version = "*",
      event = "VeryLazy",
      opts = {},
    },

    -- Terminal Neovim only
    {
      "nvim-telescope/telescope.nvim",
      dependencies = { "nvim-lua/plenary.nvim" },
      cond = not vim.g.vscode,
      keys = {
        { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
        { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
        { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
      },
      opts = {},
    },
    {
      "lewis6991/gitsigns.nvim",
      cond = not vim.g.vscode,
      event = { "BufReadPre", "BufNewFile" },
      opts = {},
    },
    {
      "tpope/vim-fugitive",
      cond = not vim.g.vscode,
      cmd = {
        "Git",
        "G",
        "Gdiffsplit",
        "Gvdiffsplit",
        "Gread",
        "Gwrite",
        "Ggrep",
        "GMove",
        "GDelete",
        "GBrowse",
      },
    },
    {
      "mbbill/undotree",
      cond = not vim.g.vscode,
      keys = {
        { "<leader>u", "<cmd>UndotreeToggle<cr>", desc = "Toggle Undotree" },
      },
    },
    {
      "nvim-treesitter/nvim-treesitter",
      branch = "master",
      cond = not vim.g.vscode,
      build = ":TSUpdate",
      event = { "BufReadPost", "BufNewFile" },
      opts = {
        ensure_installed = {
          "php",
          "javascript",
          "typescript",
          "tsx",
          "vue",
          "html",
          "css",
          "scss",
          "json",
          "yaml",
          "rust",
          "markdown",
          "bash",
          "lua",
        },
        highlight = { enable = true },
        indent = { enable = true },
      },
      config = function(_, opts)
        require("nvim-treesitter.configs").setup(opts)
      end,
    },
  }, {
    checker = { enabled = false },
    change_detection = { notify = false },
  })
end

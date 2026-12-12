local opt = vim.opt

opt.clipboard = "unnamedplus"
opt.termguicolors = true
opt.background = "dark"
opt.number = true
opt.relativenumber = false
opt.cursorline = true
opt.signcolumn = "yes"
opt.colorcolumn = "80,120"
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.splitbelow = true
opt.splitright = true
opt.mouse = "a"
opt.showmode = false
opt.laststatus = 3
opt.showtabline = 2
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.expandtab = true
opt.tabstop = 8
opt.softtabstop = 4
opt.shiftwidth = 4
opt.textwidth = 0
opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 500
opt.confirm = true
opt.autoread = true
opt.listchars = { tab = "> ", trail = ".", nbsp = "+" }

local group = vim.api.nvim_create_augroup("Dotfiles", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.on_yank()
  end,
})
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = group,
  command = "checktime",
})
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function()
    vim.opt_local.formatoptions:remove({ "r", "o" })
  end,
})

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = false,
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "E",
      [vim.diagnostic.severity.WARN] = "W",
      [vim.diagnostic.severity.INFO] = "I",
      [vim.diagnostic.severity.HINT] = "H",
    },
  },
})

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.keymaps")

if vim.fn.has("nvim-0.13") == 0 then
  vim.notify("This IDE configuration targets Neovim 0.13+. Basic editing is still available.", vim.log.levels.WARN)
  return
end

require("config.lazy")
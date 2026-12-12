local path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(path) then
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    path,
  })
  if vim.v.shell_error ~= 0 then
    vim.notify("Plugin manager installation failed; basic editing is available.\n" .. output, vim.log.levels.ERROR)
    return
  end
end
vim.opt.rtp:prepend(path)

require("lazy").setup({
  spec = { { "folke/lazy.nvim", version = "*" }, { import = "plugins" } },
  rocks = { enabled = false },
  change_detection = { notify = false },
  checker = { enabled = false },
})

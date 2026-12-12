local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlighting" })
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Close buffer (keep unsaved changes safe)" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("t", "<C-\\><C-n>", "<C-\\><C-n>", { desc = "Terminal normal mode" })
map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Split vertically" })
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "Split horizontally" })
map("n", "<leader>xx", vim.diagnostic.setloclist, { desc = "List diagnostics" })
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Show diagnostic" })

-- Retain useful muscle memory from .vimrc, without sourcing its old plugins/autocommands.
map("n", "Q", "gqap", { desc = "Reflow paragraph" })
map("x", "Q", "gq", { desc = "Reflow selection" })
map("x", "<Tab>", ">gv", { desc = "Indent selection" })
map("x", "<S-Tab>", "<gv", { desc = "Unindent selection" })
map("n", "<F2>", "<cmd>set list!<cr>", { desc = "Toggle whitespace" })
map("n", "<F3>", "<cmd>set hlsearch!<cr>", { desc = "Toggle search highlighting" })

for index = 1, 10 do
  local key = tostring(index % 10)
  local function select_buffer()
    require("bufferline").go_to(index, true)
  end
  map({ "n", "i" }, "<M-" .. key .. ">", select_buffer, { desc = "Select file " .. index })
  map("n", "<leader>" .. key, select_buffer, { desc = "Select file " .. index })
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("DotfilesLsp", { clear = true }),
  callback = function(event)
    local function lsp_map(key, action, desc)
      map("n", key, action, { buffer = event.buf, desc = desc })
    end
    lsp_map("gd", vim.lsp.buf.definition, "Go to definition")
    lsp_map("gD", vim.lsp.buf.declaration, "Go to declaration")
    lsp_map("gr", vim.lsp.buf.references, "References")
    lsp_map("gi", vim.lsp.buf.implementation, "Implementation")
    lsp_map("K", vim.lsp.buf.hover, "Hover documentation")
    lsp_map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    lsp_map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    lsp_map("<leader>cf", function()
      vim.lsp.buf.format({ async = true })
    end, "Format buffer")
  end,
})

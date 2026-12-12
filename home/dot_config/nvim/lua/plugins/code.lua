return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    opts = {
      keymap = { preset = "default" },
      fuzzy = { implementation = "lua" },
      completion = {
        menu = { draw = { columns = { { "label", "label_description", gap = 1 }, { "kind" } } } },
        documentation = { auto_show = true },
      },
      signature = { enabled = true },
      sources = {
        per_filetype = { kql = { "omni", "path", "buffer" } },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "mason-org/mason-lspconfig.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } } } },
      })
      vim.lsp.config("pyright", {
        before_init = function(_, config)
          local python = config.root_dir and vim.fs.joinpath(config.root_dir, ".venv", "bin", "python")
          if not python or vim.fn.executable(python) == 0 then
            python = vim.env.VIRTUAL_ENV and vim.fs.joinpath(vim.env.VIRTUAL_ENV, "bin", "python")
          end
          if python and vim.fn.executable(python) == 1 then
            config.settings.python.pythonPath = python
          end
        end,
        settings = { pyright = { disableOrganizeImports = true } },
      })
      vim.lsp.config("ruff", {
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      })
      vim.lsp.config("roslyn_ls", {
        settings = {
          ["csharp|background_analysis"] = {
            ["background_analysis.dotnet_analyzer_diagnostics_scope"] = "openFiles",
            ["background_analysis.dotnet_compiler_diagnostics_scope"] = "openFiles",
          },
        },
      })
      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "bashls", "pyright", "ruff", "gopls", "rust_analyzer", "roslyn_ls" },
        automatic_enable = true,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({})
      require("nvim-treesitter").install({
        "lua", "vim", "vimdoc", "bash", "python", "go", "rust", "c_sharp",
        "json", "yaml", "markdown", "markdown_inline",
      })
      local group = vim.api.nvim_create_augroup("DotfilesTreesitter", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        callback = function(event)
          -- Keep Vim's syntax highlighting when a parser is not installed yet.
          pcall(vim.treesitter.start, event.buf)
        end,
      })
    end,
  },
  {
    "Zaph-x/kql-nvim",
    main = "kql",
    ft = "kql",
    init = function()
      vim.filetype.add({ extension = { kql = "kql", csl = "kql" } })
    end,
    opts = {
      keymaps = { complete = false },
    },
  },
}

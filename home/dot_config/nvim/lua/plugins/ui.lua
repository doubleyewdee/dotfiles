return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      flavour = "mocha",
      transparent_background = false,
      no_italic = true,
      dim_inactive = { enabled = false },
      custom_highlights = function(colors)
        return {
          Comment = { fg = colors.subtext1 },
          LineNr = { fg = colors.subtext0 },
        }
      end,
    },
  },
  {
    "scottmckendry/cyberdream.nvim",
    opts = { transparent = false, italic_comments = false },
  },
  {
    "rose-pine/neovim",
    name = "rose-pine",
    opts = {
      dim_inactive_windows = false,
      styles = { italic = false, transparency = false },
    },
  },
  {
    "tiagovla/tokyodark.nvim",
    priority = 1000,
    opts = {
      transparent_background = false,
      styles = {
        comments = { italic = false },
        keywords = { italic = false },
        identifiers = { italic = false },
      },
    },
    config = function(_, opts)
      require("tokyodark").setup(opts)
      vim.cmd.colorscheme("tokyodark")
    end,
  },
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        numbers = function(opts)
          return tostring(opts.ordinal)
        end,
        show_buffer_close_icons = false,
        show_close_icon = false,
        modified_icon = "+",
        left_trunc_marker = "<",
        right_trunc_marker = ">",
        indicator = { style = "underline" },
        separator_style = "thin",
        close_command = "bdelete %d",
        right_mouse_command = "bdelete %d",
        offsets = { { filetype = "NvimTree", text = "Files", text_align = "left" } },
      },
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "auto",
        component_separators = "|",
        section_separators = "",
      },
      sections = {
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "diagnostics", "filetype" },
      },
    },
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "classic",
      icons = { mappings = false },
      spec = {
        { "<leader>a", group = "AI" },
        { "<leader>b", group = "Buffers" },
        { "<leader>c", group = "Code" },
        { "<leader>f", group = "Find" },
        { "<leader>s", group = "Splits" },
        { "<leader>u", group = "UI" },
        { "<leader>x", group = "Diagnostics" },
      },
    },
  },
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = { "NvimTreeToggle", "NvimTreeFindFile" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file tree" },
      { "<leader>fe", "<cmd>NvimTreeFindFile<cr>", desc = "Reveal current file" },
    },
    opts = {
      view = { width = 36 },
      filters = { dotfiles = false },
    },
  },
  {
    "shortcuts/no-neck-pain.nvim",
    version = "*",
    lazy = false,
    keys = {
      { "<leader>uz", "<cmd>NoNeckPain<cr>", desc = "Toggle centered editing" },
    },
    opts = {
      width = 160,
      minSideBufferWidth = 0,
      autocmds = {
        enableOnVimEnter = true,
        enableOnTabEnter = true,
        skipEnteringNoNeckPainBuffer = true,
      },
    },
    config = function(_, opts)
      require("no-neck-pain").setup(opts)
      local ui = require("no-neck-pain.ui")
      local create_side_buffers = ui.create_side_buffers
      -- Upstream's width reclaim can squeeze fixed-width sidebars on narrow screens.
      ui.create_side_buffers = function()
        local fixed = {}
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
          if vim.wo[win].winfixwidth then
            fixed[win] = vim.api.nvim_win_get_width(win)
          end
        end
        create_side_buffers()
        for win, width in pairs(fixed) do
          if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_width(win) ~= width then
            vim.api.nvim_win_set_width(win, width)
          end
        end
      end
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons" },
    cmd = "Telescope",
    keys = {
      { "<leader>:", "<cmd>Telescope commands<cr>", desc = "Command palette" },
      { "<leader>?", "<cmd>Telescope keymaps<cr>", desc = "Search keybindings" },
      { "<C-p>", "<cmd>Telescope find_files hidden=true<cr>", desc = "Find files" },
      { "<leader>ff", "<cmd>Telescope find_files hidden=true<cr>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Search project text" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Find buffer" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Search help" },
      { "<leader>ft", "<cmd>Telescope colorscheme enable_preview=true<cr>", desc = "Preview installed themes" },
    },
    opts = { defaults = { file_ignore_patterns = { "^%.git/" } } },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "-" },
        changedelete = { text = "~" },
      },
    },
  },
}

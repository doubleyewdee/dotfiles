return {
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    opts = {
      suggestion = { enabled = false },
      panel = { enabled = false },
      nes = { enabled = false },
      should_attach = function()
        return false
      end,
    },
  },
  {
    "olimorris/codecompanion.nvim",
    version = "^19.0.0",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions" },
    keys = {
      { "<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI chat (CodeCompanion)", mode = { "n", "x" } },
      { "<leader>aa", "<cmd>CodeCompanionActions<cr>", desc = "AI actions", mode = { "n", "x" } },
      { "<leader>ai", ":CodeCompanion ", desc = "AI inline edit prompt", mode = { "n", "x" } },
      { "<leader>ay", "<cmd>CodeCompanionChat Add<cr>", desc = "Add selection to AI chat", mode = "x" },
    },
    opts = {
      interactions = {
        chat = { adapter = "copilot" },
        inline = { adapter = "copilot" },
        cmd = { adapter = "copilot" },
        background = { chat = { opts = { enabled = false } } },
      },
    },
  },
  {
    "folke/sidekick.nvim",
    cmd = "Sidekick",
    opts = {
      nes = { enabled = false },
      cli = {
        picker = "telescope",
        mux = { backend = "tmux", enabled = false },
        tools = {
          copilot = {
            -- Keep unrelated Copilot sessions in other tmux windows out of the chooser.
            is_proc = function()
              return false
            end,
          },
        },
      },
    },
    keys = {
      {
        "<leader>at",
        function()
          require("sidekick.cli").toggle({ name = "copilot", focus = true })
        end,
        desc = "AI terminal (Copilot CLI)",
      },
      {
        "<leader>as",
        function()
          require("sidekick.cli").select({ filter = { installed = true } })
        end,
        desc = "Select installed AI CLI",
      },
      {
        "<leader>af",
        function()
          require("sidekick.cli").send({ msg = "{file}" })
        end,
        desc = "Send file to AI CLI",
      },
      {
        "<leader>av",
        function()
          require("sidekick.cli").send({ msg = "{selection}" })
        end,
        mode = "x",
        desc = "Send selection to AI CLI",
      },
      {
        "<leader>ap",
        function()
          require("sidekick.cli").prompt()
        end,
        mode = { "n", "x" },
        desc = "AI CLI prompt library",
      },
    },
  },
}

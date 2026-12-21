-- lua/plugins/ui.lua — revisado em 2026-12-21
return {
  -- Tema de cores
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        style = "night",
      })
      vim.cmd([[colorscheme tokyonight]])
    end,
  },

  -- Mostra atalhos disponíveis
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "classic",
      delay = 300,
    },
  },
}

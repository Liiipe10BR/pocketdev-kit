-- lua/plugins/termux.lua — revisado em 2026-12-21
return {
  {
    "massix/termux.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      volume = { enabled = false },
      -- 120s em vez de 60s: menos chamadas ao termux-api, menos bateria.
      battery = { refresh_rate = 120 },
    },
    event = "VimEnter",
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VeryLazy",
    config = function()
      require("lualine").setup({
        options = {
          theme = "tokyonight",
          icons_enabled = true,
          component_separators = "",
          section_separators = "",
        },
        -- Enxuta pra largura do celular: saíram diff, diagnostics
        -- (sem LSP eles ficam vazios), encoding e filetype.
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch" },
          lualine_c = { { "filename", path = 1 } },
          lualine_x = {
            -- Usa as funções helper do termux.nvim, que são mais confiáveis
            {
              function()
                return require("termux").get_battery_statusline()
              end,
            },
          },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
      })
    end,
  },
}

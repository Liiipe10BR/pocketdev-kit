-- lua/plugins/init.lua — revisado em 2026-12-21
return {
  {
    "nvim-telescope/telescope.nvim",
    branch = "0.1.x",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("telescope").setup({
        defaults = {
          -- Layout vertical: o padrão horizontal aperta demais no celular.
          layout_strategy = "vertical",
          layout_config = { width = 0.95, height = 0.9, prompt_position = "top" },
          sorting_strategy = "ascending",
          file_ignore_patterns = { "^%.git/" },
        },
      })
      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Buscar arquivos" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Buscar texto no projeto" })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers abertos" })
      vim.keymap.set("n", "<leader>fs", builtin.current_buffer_fuzzy_find, { desc = "Buscar no arquivo atual" })
    end,
  },

  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      -- O netrw já é desabilitado no topo do init.lua.
      require("nvim-tree").setup({
        view = { width = 28 },
        renderer = { group_empty = true },
        filters = { dotfiles = false },
        git = { enable = true },
        -- No celular, abrir o arquivo fecha a árvore e devolve a tela.
        actions = { open_file = { quit_on_open = true } },
        update_focused_file = { enable = true },
      })
      vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Explorador de arquivos" })
    end,
  },
}

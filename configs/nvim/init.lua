-- ~/.config/nvim/init.lua — revisado em 2026-12-21

-- Desabilita o netrw ANTES dos plugins (exigência do nvim-tree).
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.mapleader = " "
vim.g.maplocalleader = " "

local o = vim.opt
o.termguicolors = true
o.number = true
o.relativenumber = true
o.mouse = "a"
o.clipboard = "unnamedplus" -- clipboard do Android
o.ignorecase = true
o.smartcase = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.wrap = false
o.linebreak = true
o.breakindent = true
o.scrolloff = 6
o.signcolumn = "yes" -- não desloca o texto quando surge um sinal
o.updatetime = 250
o.timeoutlen = 400
o.splitright = true
o.splitbelow = true
o.undofile = true -- desfazer sobrevive a fechar o arquivo
o.confirm = true -- pergunta antes de descartar alterações

-- Atalhos rápidos
vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Salvar" })
vim.keymap.set("n", "<leader>q", ":q<CR>", { desc = "Sair" })
-- Antes era :q! (descartava sem perguntar). Com confirm, ele pergunta.
vim.keymap.set("n", "<leader>Q", ":qa<CR>", { desc = "Sair de tudo" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Limpar busca" })

require("config.lazy")

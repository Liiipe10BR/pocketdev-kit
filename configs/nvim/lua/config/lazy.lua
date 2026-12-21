-- lua/config/lazy.lua — revisado em 2026-12-21
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.notify(
      "Falha ao baixar o lazy.nvim (sem internet?):\n" .. out,
      vim.log.levels.ERROR
    )
    return
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
  -- Sem checagem de atualização em segundo plano: rede e bateria
  -- no celular. Atualize manualmente com :Lazy update.
  checker = { enabled = false },
  change_detection = { notify = false },
  install = { colorscheme = { "tokyonight", "habamax" } },
})

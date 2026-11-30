-- Bootstrap the plugin manager on the first launch of Neovim.
local manager = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(manager) then
  local output = vim.fn.system({
    "git", "clone", "--branch=stable", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", manager,
  })
  if vim.v.shell_error ~= 0 then
    error("Could not install lazy.nvim: " .. output)
  end
end

vim.opt.rtp:prepend(manager)
require("lazy").setup({
  spec = { { "LazyVim/LazyVim", import = "lazyvim.plugins" } },
  install = { colorscheme = { "tokyonight", "habamax" } },
})

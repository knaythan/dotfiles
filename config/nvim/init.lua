--[[
  Neovim entry point — load config modules from `lua/`.
  Layout similar to: https://martinlwx.github.io/en/config-neovim-from-scratch/
--]]

require 'options'
require 'keymaps'
require 'autocmds'
require 'plugins'

-- vim: ts=2 sts=2 sw=2 et

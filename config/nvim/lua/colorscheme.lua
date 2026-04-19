-- Theme name applied after the colorscheme plugin calls `setup()`.
-- See: https://martinlwx.github.io/en/config-neovim-from-scratch/
local M = {
  name = 'tokyonight-night',
}

function M.load()
  local ok, err = pcall(function() vim.cmd('colorscheme ' .. M.name) end)
  if not ok then
    vim.notify(('colorscheme %s: %s'):format(M.name, tostring(err)), vim.log.levels.WARN)
  end
end

return M

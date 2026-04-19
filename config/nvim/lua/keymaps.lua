-- [[ Diagnostics ]]
-- See :help vim.diagnostic.Opts
vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_text = true,
  virtual_lines = false,
  jump = { float = true },
}

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- [[ Basic keymaps ]]
-- See `:help vim.keymap.set()`

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Optional: resize splits (from common nvim layouts)
local map_opts = { noremap = true, silent = true }
vim.keymap.set('n', '<C-Up>', ':resize -2<CR>', map_opts)
vim.keymap.set('n', '<C-Down>', ':resize +2<CR>', map_opts)
vim.keymap.set('n', '<C-Left>', ':vertical resize -2<CR>', map_opts)
vim.keymap.set('n', '<C-Right>', ':vertical resize +2<CR>', map_opts)

-- Keep visual selection when shifting indent
vim.keymap.set('v', '<', '<gv', map_opts)
vim.keymap.set('v', '>', '>gv', map_opts)

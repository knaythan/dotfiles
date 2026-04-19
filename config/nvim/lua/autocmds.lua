-- [[ Autocommands ]]
-- See `:help lua-guide-autocommands`

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

vim.api.nvim_create_autocmd('FileType', {
  desc = 'HTML: multiline auto-close after > (see lua/html_multiline_close.lua)',
  group = vim.api.nvim_create_augroup('kickstart-html-multiline-close', { clear = true }),
  pattern = 'html',
  callback = function(args)
    vim.schedule(function()
      require('html_multiline_close').attach(args.buf)
    end)
  end,
})

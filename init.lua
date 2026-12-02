require('config.options')
require('config.keybinds')
require('config.lazy')
require('config.worktree')
-- Open current file with its default macOS application
vim.keymap.set("n", "<leader>o", function()
  vim.fn.jobstart({
    "open",
    vim.fn.expand("%:p")
  }, { detach = true })
end, { desc = "Open file externally" })

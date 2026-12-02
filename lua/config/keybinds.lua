vim.g.mapleader = " "
vim.keymap.set("n", "<leader>cd", vim.cmd.Ex)

vim.keymap.set("n", "<leader>gv", "<cmd>DiffviewOpen main...HEAD<CR>", { desc = "Diffview: branch vs main" })
vim.keymap.set("n", "<leader>gc", "<cmd>DiffviewClose<CR>", { desc = "Diffview: close" })
local function git_base()
  for _, b in ipairs({ "main", "master" }) do
    vim.fn.system({ "git", "rev-parse", "--verify", "--quiet", b })
    if vim.v.shell_error == 0 then
      return b
    end
  end
end

vim.keymap.set("n", "<leader>gf", function()
  local base, file = git_base(), vim.fn.expand("%:p")
  if not base or file == "" then
    return vim.notify("Not a git repo / no file", vim.log.levels.WARN)
  end
  vim.cmd(("DiffviewOpen %s -- %s"):format(base, vim.fn.fnameescape(file)))
end, { desc = "Diffview: current file vs main" })


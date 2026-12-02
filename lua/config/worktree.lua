-- Review Claude Code worktrees (<repo>/.claude/worktrees/<name>) from nvim.
-- They are gitignored via .git/info/exclude, so telescope can't see them from the
-- main checkout; and the agent commits its work, so gitsigns-vs-HEAD is empty.
-- So: tcd into the worktree, and rebase the sign base onto merge-base with main.

local function git(args, cwd)
  local r = vim.system(vim.list_extend({ "git" }, args), {
    cwd = cwd or vim.fn.getcwd(),
    text = true,
  }):wait()
  return r.code == 0 and vim.trim(r.stdout) or nil
end

local function parse(out)
  local wts = {}
  for line in out:gmatch("[^\n]+") do
    local path = line:match("^worktree (.+)")
    local branch = line:match("^branch refs/heads/(.+)")
    if path then
      wts[#wts + 1] = { path = path }
    elseif branch and #wts > 0 then
      wts[#wts].branch = branch
    end
  end
  return wts
end

-- Default branch to diff against. Repos here use main; master is the fallback.
local function base(cwd)
  for _, b in ipairs({ "main", "master" }) do
    if git({ "rev-parse", "--verify", "--quiet", b }, cwd) then
      return b
    end
  end
end

local function enter(wt)
  vim.cmd.tcd(wt.path)
  local b = base(wt.path)
  local mb = b and git({ "merge-base", b, "HEAD" }, wt.path)
  if mb then
    pcall(function() require("gitsigns").change_base(mb, true) end)
  end
  vim.notify(("worktree: %s   signs vs %s"):format(wt.branch or wt.path, b or "HEAD"))
  require("telescope.builtin").find_files()
end

-- <leader>gw: pick a worktree -> tab-local cwd + signs vs main + file picker.
-- Everything else then follows cwd: <leader>ff, <leader>fg, <leader>gg (lazygit).
vim.keymap.set("n", "<leader>gw", function()
  local out = git({ "worktree", "list", "--porcelain" })
  if not out then
    return vim.notify("not a git repo", vim.log.levels.WARN)
  end
  vim.ui.select(parse(out), {
    prompt = "Worktree",
    format_item = function(wt)
      return ("%s  [%s]"):format(vim.fn.fnamemodify(wt.path, ":t"), wt.branch or "detached")
    end,
  }, function(wt)
    if wt then enter(wt) end
  end)
end, { desc = "Git: enter worktree" })

-- <leader>gd: the whole worktree diff vs main in one scratch buffer.
vim.keymap.set("n", "<leader>gd", function()
  local b = base()
  local d = b and git({ "diff", b .. "...HEAD" })
  if not d or d == "" then
    return vim.notify("no changes vs " .. (b or "main/master"), vim.log.levels.WARN)
  end
  vim.cmd("tabnew")
  vim.bo.buftype, vim.bo.bufhidden, vim.bo.swapfile = "nofile", "wipe", false
  vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(d, "\n"))
  vim.bo.filetype, vim.bo.modifiable = "diff", false
end, { desc = "Git: full diff vs main (worktree review)" })

-- self-check: nvim -l ~/.config/nvim/lua/config/worktree.lua
if ... == nil then
  local wts = parse(
    "worktree /a\nHEAD aaa\nbranch refs/heads/main\n\n"
      .. "worktree /b/c\nHEAD bbb\nbranch refs/heads/worktree-fix-thing\n\n"
      .. "worktree /d\nHEAD ccc\ndetached\n"
  )
  assert(#wts == 3, "got " .. #wts)
  assert(wts[1].path == "/a" and wts[1].branch == "main")
  assert(wts[2].path == "/b/c" and wts[2].branch == "worktree-fix-thing")
  assert(wts[3].path == "/d" and wts[3].branch == nil, "detached must have no branch")
  print("ok")
end

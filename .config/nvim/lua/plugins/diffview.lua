local function default_branch()
  for _, ref in ipairs({ "origin/main", "origin/master", "main", "master" }) do
    if vim.system({ "git", "rev-parse", "--verify", "--quiet", ref }):wait().code == 0 then
      return ref
    end
  end
end

local function open_branch_diff()
  local base = default_branch()
  if not base then
    vim.notify("No main or master branch found", vim.log.levels.WARN)
    return
  end
  vim.cmd("DiffviewOpen " .. base .. "...HEAD --imply-local")
end

local close = { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } }

return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewFileHistory" },
  keys = {
    { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Diffview (uncommitted)" },
    { "<leader>gV", open_branch_diff, desc = "Diffview (branch vs main)" },
    { "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview File History" },
  },
  opts = {
    keymaps = {
      view = { close },
      file_panel = { close },
      file_history_panel = { close },
    },
  },
}

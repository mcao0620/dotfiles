local function default_branch()
  local ref = vim.fn.systemlist({ "git", "symbolic-ref", "--short", "refs/remotes/origin/HEAD" })[1]
  return vim.v.shell_error == 0 and ref:gsub("^origin/", "") or "main"
end

-- Open the PR that introduced the current line: "(#123)" in the commit subject, else ask gh
local function browse_line_pr()
  local file = vim.api.nvim_buf_get_name(0)
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local blame = vim.fn.systemlist({ "git", "blame", "--porcelain", "-L", line .. "," .. line, "--", file })
  local sha = blame[1] and blame[1]:match("^(%x+)")
  if vim.v.shell_error ~= 0 or not sha or sha:match("^0+$") then
    return vim.notify("Line isn't committed yet", vim.log.levels.WARN)
  end

  for _, l in ipairs(blame) do
    local pr = l:match("^summary .*%(#(%d+)%)")
    if pr then
      return vim.system({ "gh", "browse", pr })
    end
  end

  vim.system({ "gh", "pr", "list", "--state", "all", "--search", sha, "--json", "url", "-q", ".[0].url" }, { text = true }, function(r)
    local url = vim.trim(r.stdout or "")
    vim.schedule(function()
      if url ~= "" then
        vim.ui.open(url)
      else
        vim.notify("No PR found for " .. sha:sub(1, 8), vim.log.levels.WARN)
      end
    end)
  end)
end

return {
  {
    "lewis6991/gitsigns.nvim",
    opts = { current_line_blame = true },
    keys = { { "<leader>gpr", browse_line_pr, desc = "Browse PR for current line" } },
  },

  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>gm",
        function() Snacks.gitbrowse({ what = "file", branch = default_branch() }) end,
        mode = { "n", "v" },
        desc = "Open file on default branch in browser",
      },
    },
  },

  -- Our own floating lazygit (toggle with Ctrl+/, see config/keymaps.lua)
  { dir = vim.fn.stdpath("config") .. "/local-plugins/floating-lazygit", name = "floating-lazygit", lazy = true },
}

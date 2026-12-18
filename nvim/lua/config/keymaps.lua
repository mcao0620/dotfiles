local map = vim.keymap.set

map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "<leader>ww", "<Cmd>w!<CR>", { desc = "Force write" })

-- J is unbound on purpose; <leader>jl joins instead (count-aware: 3<leader>jl joins 4 lines)
map("n", "J", "")
map("n", "<leader>jl", function()
  vim.cmd("normal! " .. (vim.v.count1 + 1) .. "J")
end, { desc = "Join lines" })

map("n", "<leader>yp", function()
  local path = vim.fn.expand("%")
  vim.fn.setreg("+", path)
  vim.notify(path)
end, { desc = "Yank relative file path" })

-- Floating lazygit. Ghostty/Rex send <C-/>; other terminals send <C-_> for the same keys.
-- This replaces LazyVim's Ctrl+/ terminal toggle (still available on <leader>ft).
for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
  map({ "n", "t" }, lhs, function()
    require("floating-lazygit").toggle()
  end, { desc = "Toggle floating lazygit" })
end

-- Preview markdown: a live-reloading glow pane when inside Rex, MarkEdit otherwise
map("n", "<leader>o", function()
  local file = vim.fn.expand("%:p")
  if file == "" then
    return vim.notify("No file to preview", vim.log.levels.WARN)
  end
  if vim.env.TERM_PROGRAM == "rex" then
    vim.system({ "rex", "split", "--", "glow", "--tui", file })
  else
    vim.system({ "open", "-a", "MarkEdit", file })
  end
end, { desc = "Preview markdown" })

-- Split a one-line call's arguments onto separate lines:
--   foo(a, bar(b, c), d).baz()  ->  foo(\n    a,\n    bar(b, c),\n    d,\n) .baz()
map("n", "<leader>ts", function()
  local indent, func, argstr, trailing = vim.api.nvim_get_current_line():match("^(%s*)([%w_%.:]+)%s*%((.*)%)%s*(.-)%s*$")
  if not func then
    return vim.notify("Current line doesn't look like a function call")
  end

  local args, current, depth = {}, {}, 0
  local function push()
    local arg = vim.trim(table.concat(current))
    if arg ~= "" then
      table.insert(args, arg)
    end
    current = {}
  end
  for c in argstr:gmatch(".") do
    if c:match("[%(%[{]") then
      depth = depth + 1
    elseif c:match("[%)%]}]") then
      depth = depth - 1
    end
    if c == "," and depth == 0 then
      push()
    else
      table.insert(current, c)
    end
  end
  push()
  if #args == 0 then
    return vim.notify("No arguments found")
  end

  local lines = { indent .. func .. "(" }
  for _, arg in ipairs(args) do
    table.insert(lines, indent .. "    " .. arg .. ",")
  end
  table.insert(lines, indent .. ")" .. (trailing ~= "" and " " .. trailing or ""))
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  vim.api.nvim_buf_set_lines(0, row, row + 1, false, lines)
end, { desc = "Split function args" })

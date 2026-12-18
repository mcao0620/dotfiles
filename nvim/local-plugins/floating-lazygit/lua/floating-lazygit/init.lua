-- A near-fullscreen floating lazygit that keeps running while hidden,
-- so toggling it back is instant and keeps your place.
local M = {}

local buf, win = -1, -1
local augroup = vim.api.nvim_create_augroup("FloatingLazygit", { clear = true })
local SIZE = 0.98

local function win_config()
  local width, height = math.floor(vim.o.columns * SIZE), math.floor(vim.o.lines * SIZE)
  return {
    relative = "editor",
    style = "minimal",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
  }
end

local function is_open()
  return vim.api.nvim_win_is_valid(win)
end

function M.toggle()
  if is_open() then
    vim.api.nvim_win_hide(win)
    return
  end

  if not vim.api.nvim_buf_is_valid(buf) then
    buf = vim.api.nvim_create_buf(false, true)
  end
  -- Every new window inherits the global sidescrolloff (8 in LazyVim). lazygit keeps
  -- its cursor in the last column, so on reopen the view would scroll 8 columns
  -- sideways and cut off the left edge. Set it before entering the window.
  win = vim.api.nvim_open_win(buf, false, win_config())
  vim.wo[win].sidescrolloff = 0
  vim.wo[win].scrolloff = 0
  vim.api.nvim_set_current_win(win)
  vim.fn.winrestview({ leftcol = 0 })

  if vim.bo[buf].buftype ~= "terminal" then
    vim.fn.jobstart("lazygit", {
      term = true,
      on_exit = function() -- quitting lazygit with q closes the float
        if is_open() then
          vim.api.nvim_win_close(win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
      end,
    })
  end
  vim.cmd.startinsert()
end

vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  callback = function()
    if is_open() then
      vim.api.nvim_win_set_config(win, win_config())
    end
  end,
})

-- Coming back to Neovim with lazygit open: focus it and resume typing into it
vim.api.nvim_create_autocmd("FocusGained", {
  group = augroup,
  callback = function()
    if is_open() then
      vim.api.nvim_set_current_win(win)
      vim.cmd.startinsert()
    end
  end,
})

-- Called by lazygit's `e` (see lazygit/config.yml): hide the float, open the file
-- in the editor window underneath, and leave lazygit running for next time.
function M.edit(file, line)
  if is_open() then
    vim.api.nvim_win_hide(win)
  end
  vim.cmd.stopinsert()
  vim.cmd.edit(vim.fn.fnameescape(file))
  if line and line > 0 then
    pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 })
    vim.cmd("normal! zz")
  end
end

vim.api.nvim_create_user_command("FloatingLazygitToggle", M.toggle, {})

-- :FloatingLazygitEdit <line> <file>; lazygit wraps the file in single quotes
vim.api.nvim_create_user_command("FloatingLazygitEdit", function(opts)
  local line, file = opts.args:match("^(%d+)%s+(.+)$")
  file = file:gsub("^'(.*)'$", "%1"):gsub("'\\''", "'")
  M.edit(file, tonumber(line))
end, { nargs = "+" })

return M

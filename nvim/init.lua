-- `nvim some/folder` makes that folder the cwd
if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  vim.api.nvim_set_current_dir(vim.fn.argv(0))
end

-- No file watcher needed: since Neovim 0.13, 'autoread' (on by default) uses
-- file system watchers, so buffers reload in real time when agents edit files.

require("config.lazy")

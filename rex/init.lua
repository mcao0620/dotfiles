-- Rex config: https://www.superlogical.com/rex/docs/customize/config
-- Apply changes with `rex config reload` (Rex does not watch this file).

-- Vim-style pane navigation
rex.bind("ctrl+h", "pane.focus.left")
rex.bind("ctrl+j", "pane.focus.down")
rex.bind("ctrl+k", "pane.focus.up")
rex.bind("ctrl+l", "pane.focus.right")

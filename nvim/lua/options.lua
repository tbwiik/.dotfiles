require "nvchad.options"

-- add yours here!

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!

vim.opt.autoread = true
vim.opt.guicursor =
  "n-v-c:block-blinkwait700-blinkoff400-blinkon250,"
  .. "i-ci-ve:ver25-blinkwait700-blinkoff400-blinkon250,"
  .. "r-cr-o:hor20-blinkwait700-blinkoff400-blinkon250"

-- terminal tab title: "<cwd folder> (<git branch>)"
vim.opt.title = true
vim.opt.titlestring = "%{fnamemodify(getcwd(), ':t')"
  .. " . (get(b:, 'gitsigns_head', '') != '' ? ' (' . b:gitsigns_head . ')' : '')}"

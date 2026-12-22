-- Reference list:
-- https://github.com/lettertwo/config/blob/0b56ed8f5b0e8c1186ca29cbf8623ed64976568e/nvim/lua/config/keymaps.lua

local keymap = vim.keymap
local opts = { noremap = true, silent = true }

-- ---------- Usage Description ----------
-- <C-?> means 'ctrl + ?'
-- <A-?> means 'alt + ?'
-- ---------------------------------------

keymap.set("n", "<leader>q", ":q<CR>", opts)
keymap.set("n", "<leader>Q", ":qa<CR>", opts)

-- visual line
-- no highlight
keymap.set("n", "<leader>nh", ":nohl<CR>", opts)

-- close current window <C-w>c
-- close other window <C-w>o

-- indent code in 'Normal Mode'
keymap.set("v", "<", "<gv", opts)
keymap.set("v", ">", ">gv", opts)

-- move code up or down in 'Normal Mode'
keymap.set("v", "J", ":move '>+1<CR>gv-gv", opts)
keymap.set("v", "K", ":move '<-2<CR>gv-gv", opts)

-- Window resize (<C-Left/Right/Up/Down>) and pane navigation (<C-hjkl>) now
-- live in plugin/finder/navigation.lua's smart-splits.nvim spec, so the same
-- keys also resize/navigate across tmux panes, not just nvim splits.

-- equivalent scale: <C-w>=

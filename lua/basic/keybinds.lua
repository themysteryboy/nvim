-- set leader to space
vim.g.mapleader = " "

vim.keybinds = {
    gmap = vim.api.nvim_set_keymap,
    bmap = vim.api.nvim_buf_set_keymap,
    dgmap = vim.api.nvim_del_keymap,
    dbmap = vim.api.nvim_buf_del_keymap,
    opts = {noremap = true, silent = true}
}

-- Make change half page to 10 lines
vim.keybinds.gmap("n", "<C-u>", "10k", vim.keybinds.opts)
vim.keybinds.gmap("n", "<C-d>", "10j", vim.keybinds.opts)

vim.keybinds.gmap("n", "Q", ":q<CR>", vim.keybinds.opts)
vim.keybinds.gmap("n", "S", ":w<CR>", vim.keybinds.opts)
vim.keybinds.gmap("n", "<TAB>l", ":BufferLineCycleNext<CR>", vim.keybinds.opts)
vim.keybinds.gmap("n", "<TAB>h", ":BufferLineCyclePrev<CR>", vim.keybinds.opts)
vim.keybinds.gmap("n", "<leader>h", "<C-w>h", vim.keybinds.opts)
vim.keybinds.gmap("n", "<leader>l", "<C-w>l", vim.keybinds.opts)
vim.keybinds.gmap("n", "<leader>j", "<C-w>j", vim.keybinds.opts)
vim.keybinds.gmap("n", "<leader>k", "<C-w>k", vim.keybinds.opts)
vim.keybinds.gmap("n", "<TAB>n", ":tab split ", vim.keybinds.opts)

-- Use tt to toggle nvimtree
vim.keybinds.gmap("n", "tt", "<cmd>NvimTreeToggle<CR>", vim.keybinds.opts)

-- Moving in insert mode
vim.keybinds.gmap("i", "<A-k>", "<up>", vim.keybinds.opts)
vim.keybinds.gmap("i", "<A-j>", "<down>", vim.keybinds.opts)
vim.keybinds.gmap("i", "<A-h>", "<left>", vim.keybinds.opts)
vim.keybinds.gmap("i", "<A-l>", "<right>", vim.keybinds.opts)

-- change size of screencast
vim.keybinds.gmap("n", "<C-up>", "<cmd>res +1<CR>", vim.keybinds.opts)
vim.keybinds.gmap("n", "<C-down>", "<cmd>res -1<CR>", vim.keybinds.opts)
vim.keybinds.gmap("n", "<C-left>", "<cmd>vertical resize-1<CR>", vim.keybinds.opts)
vim.keybinds.gmap("n", "<C-right>", "<cmd>vertical resize+1<CR>", vim.keybinds.opts)

-- Use ESC to set nohlsearch
vim.keybinds.gmap("n", "<ESC>", ":nohlsearch<CR>", vim.keybinds.opts)

-- Keep mappings available before the first plugin command.
for key, picker in pairs({
    ff = "find_files", fw = "live_grep", fb = "buffers",
    fh = "help_tags", fo = "oldfiles", fm = "marks",
}) do
    vim.keybinds.gmap("n", key, "<cmd>Telescope " .. picker .. " theme=dropdown<CR>", vim.keybinds.opts)
end

-- Exit insert mode in term
vim.keybinds.gmap("t", "<Esc>", "<C-\\><C-n>", vim.keybinds.opts)
-- open float term
vim.keybinds.gmap("n", "<leader>tt", "<cmd>lua require('toggleterm').float_toggle()<CR>", vim.keybinds.opts)
-- open or close all terms
vim.keybinds.gmap("n", "<leader>ta", "<cmd>ToggleTermToggleAll<CR>", vim.keybinds.opts)

-- K opens the hover window. A second K focuses it.
vim.keymap.set("n", "K", function()
    vim.lsp.buf.hover({ border = "single" })
end, vim.keybinds.opts)

local saga_commands = {
    ["gd"] = "peek_definition",
    ["<leader>e"] = "show_line_diagnostics",
    ["[d"] = "diagnostic_jump_prev",
    ["]d"] = "diagnostic_jump_next",
    ["<leader>rn"] = "rename",
    ["<leader>ca"] = "code_action",
}
for key, command in pairs(saga_commands) do
    vim.keymap.set("n", key, "<cmd>Lspsaga " .. command .. "<CR>", vim.keybinds.opts)
end
vim.keymap.set("v", "<leader>ca", "<cmd>Lspsaga code_action<CR>", vim.keybinds.opts)

vim.keybinds.gmap("n", "<leader>ft", "<cmd>TodoTelescope theme=dropdown<CR>", vim.keybinds.opts)

-- Retain the original search messages, counts and wrap behaviour.
for _, key in ipairs({ "n", "N" }) do
    vim.keymap.set("n", key, function() vim.cmd("normal! " .. vim.v.count1 .. key) end, vim.keybinds.opts)
end
for _, key in ipairs({ "*", "#", "g*", "g#" }) do
    vim.keymap.set("n", key, key, vim.keybinds.opts)
end

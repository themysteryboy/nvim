vim.g.undotree_dir = "~/.cache/nvim/undodir"

-- ToggleTerm and Bufferline still call the pre-0.13 name of vim.nonnil.
if vim.fn.has("nvim-0.13") == 1 and vim.F then
    vim.F.if_nil = vim.nonnil
end

-- Keep Python and Node providers separate from project environments.
local tools = vim.fn.stdpath("data") .. "/tools"
if vim.fn.isdirectory(tools .. "/bin") == 1 then
    vim.env.PATH = vim.env.PATH .. ":" .. tools .. "/bin"
end
local python = tools .. "/python/bin/python"
local node = tools .. "/node/node_modules/neovim/bin/cli.js"
if vim.fn.executable(python) == 1 then
    vim.g.python3_host_prog = python
end
if vim.fn.executable(node) == 1 then
    vim.g.node_host_prog = node
end

-- Additional file types recognized by gopls and clangd.
vim.filetype.add({
    extension = { gotmpl = "gotmpl" },
    pattern = {
        [".*%.c%.doxygen"] = "c.doxygen",
        [".*%.cpp%.doxygen"] = "cpp.doxygen",
    },
})

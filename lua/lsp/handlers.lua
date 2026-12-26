-- Signs settings（Nerd Font v3 Icons）
local signs = { text = {}, numhl = {} }
for name, icon in pairs({ Error = " ", Warn = " ", Hint = "󰏎 ", Info = " " }) do
    local severity = vim.diagnostic.severity[name:upper()]
    signs.text[severity] = icon
    signs.numhl[severity] = "DiagnosticSign" .. name
end

-- UI Settings
vim.diagnostic.config({
    virtual_text = false,
    signs = signs,
    underline = true,
    update_in_insert = true,
    severity_sort = true,
})

vim.keymap.set("n", "<space>q", vim.diagnostic.setloclist, { silent = true })

-- Global preview, hover and code action mappings live in basic.keybinds.
local function show_workspaces()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
end

local bindings = {
    ["gD"] = vim.lsp.buf.declaration,
    ["gi"] = vim.lsp.buf.implementation,
    ["gr"] = vim.lsp.buf.references,
    ["<C-k>"] = vim.lsp.buf.signature_help,
    ["<space>wa"] = vim.lsp.buf.add_workspace_folder,
    ["<space>wr"] = vim.lsp.buf.remove_workspace_folder,
    ["<space>wl"] = show_workspaces,
    ["<space>D"] = vim.lsp.buf.type_definition,
    ["<space>f"] = vim.lsp.buf.format,
}

local function on_attach(_, bufnr)
    vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"
    local opts = { silent = true, buffer = bufnr }
    for key, action in pairs(bindings) do
        vim.keymap.set("n", key, action, opts)
    end
end

return { on_attach = on_attach }

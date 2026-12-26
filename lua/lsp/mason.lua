local mason = require("mason")
local mason_lspconfig = require("mason-lspconfig")
local on_attach = require("lsp.handlers").on_attach
local capabilities = require("cmp_nvim_lsp").default_capabilities()

mason.setup()

mason_lspconfig.setup({
    ensure_installed = {
        "clangd",  -- C/C++
        "pyright", -- Python
        "ts_ls",   -- JavaScript/TS
        "cssls",   -- CSS
        "html",    -- HTML
        "lua_ls",  -- Lua
        "gopls",   -- Go
    },
    automatic_enable = false,
})

-- Include servers installed manually via :Mason as well.
local installed = mason_lspconfig.get_installed_servers()
for _, server in ipairs(installed) do
    vim.lsp.config(server, {
        capabilities = capabilities,
        on_attach = on_attach,
    })
end
if #installed > 0 then
    vim.lsp.enable(installed)
end

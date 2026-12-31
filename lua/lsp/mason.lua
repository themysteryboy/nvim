local M = {}
local root = vim.fn.stdpath("data") .. "/mason"
local servers = {
    clangd = "clangd", gopls = "gopls", pyright = "pyright",
    ["lua-language-server"] = "lua_ls", ["typescript-language-server"] = "ts_ls",
    ["css-lsp"] = "cssls", ["html-lsp"] = "html",
}

function M.setup()
    require("mason").setup({ PATH = "skip" })
    require("mason-lspconfig").setup({
        ensure_installed = vim.tbl_values(servers),
        automatic_enable = false,
    })
end

-- Use Mason's registry for first install, partial installs and additional tools.
local function installed()
    local found = {}
    for name in vim.fs.dir(root .. "/packages") do
        if not servers[name] or not vim.uv.fs_stat(root .. "/packages/" .. name .. "/mason-receipt.json") then
            return require("mason-lspconfig").get_installed_servers()
        end
        found[#found + 1] = servers[name]
    end
    if #found == vim.tbl_count(servers) then return found end
    return require("mason-lspconfig").get_installed_servers()
end

function M.enable()
    vim.env.MASON = root
    vim.env.PATH = root .. "/bin:" .. vim.env.PATH
    local config = {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
        on_attach = require("lsp.handlers").on_attach,
    }
    local active = installed()
    for _, server in ipairs(active) do vim.lsp.config(server, config) end
    if #active > 0 then vim.lsp.enable(active) end
end

return M

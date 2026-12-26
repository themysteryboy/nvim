local kind_icons = {
    Text = "󰉿",
    Method = "󰆧",
    Function = "󰊕",
    Constructor = "",
    Field = "󰇽",
    Variable = "󰂡",
    Class = "󰠗",
    Interface = "󰕘",
    Module = "󰆩",
    Property = "󰜢",
    Unit = "󰑭",
    Value = "󰎠",
    Enum = "󰒻",
    Keyword = "󰌋",
    Snippet = "󰃐",
    Color = "󰏘",
    File = "󰈙",
    Reference = "󰈇",
    Folder = "󰉋",
    EnumMember = "󰅨",
    Constant = "󰏿",
    Struct = "󰙅",
    Event = "󰆍",
    Operator = "󰆕",
    TypeParameter = "󰊄",
}

-- These tables are shared across the entire completion menu.
for kind, icon in pairs(kind_icons) do
    kind_icons[kind] = icon .. " "
end
local menus = {
    nvim_lsp = "LSP", nvim_lua = "NVIM_LUA", luasnip = "Snip",
    buffer = "Buf", path = "Path", spell = "Spell", calc = "Calc",
}
local max_chars = 20
local function format(entry, item)
    item.kind = kind_icons[item.kind] or "nil "
    item.menu = menus[entry.source.name]
    local label = item.abbr
    -- A short byte string cannot exceed the character limit.
    if #label > max_chars then
        local boundary = vim.str_byteindex(label, "utf-32", max_chars, false)
        if boundary < #label then
            item.abbr = label:sub(1, boundary) .. "…"
        end
    end
    return item
end

local luasnip = require("luasnip")
local cmp = require("cmp")
cmp.setup {
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
        end,
    },
    window = {
        completion = cmp.config.window.bordered(),
        documentation = cmp.config.window.bordered(),
    },
    formatting = {
        fields = { "kind", "abbr" },
        format = format,
    },

    mapping = cmp.mapping.preset.insert({
        ["<C-k>"] = cmp.mapping.select_prev_item(),
        ["<C-j>"] = cmp.mapping.select_next_item(),
        ['<CR>'] = cmp.mapping.confirm {
            behavior = cmp.ConfirmBehavior.Replace,
            select = true,
        },
        ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
                luasnip.expand_or_jump()
            else
                fallback()
            end
        end, { 'i', 's' }),
        ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
                luasnip.jump(-1)
            else
                fallback()
            end
        end, { 'i', 's' }),
    }),

    sources = {
        { name = "nvim_lsp" },
        { name = "nvim_lua" },
        { name = "luasnip" },
        { name = "buffer" },
        { name = "path" },
        { name = "calc" },
        { name = "spell" },
    },
}

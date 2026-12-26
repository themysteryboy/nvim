local toggleterm = require("toggleterm")
local keys = vim.keybinds

toggleterm.setup({ start_in_insert = true, size = 15 })

local float = require("toggleterm.terminal").Terminal:new({
    hidden = true,
    direction = "float",
    float_opts = { border = "double" },
    on_open = function(term)
        keys.dgmap("t", "<Esc>")
        keys.bmap(term.bufnr, "t", "<Tab><Esc>", "<C-\\><C-n>:close<CR>", keys.opts)
    end,
    on_close = function()
        keys.gmap("t", "<Esc>", "<C-\\><C-n>", keys.opts)
    end,
})

function toggleterm.float_toggle()
    float:toggle()
end

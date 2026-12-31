local api, fn = vim.api, vim.fn
local skip = { gitcommit = true, gitrebase = true, svn = true, hgcommit = true }
local group = api.nvim_create_augroup("RestoreCursor", { clear = true })

api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(ev) vim.b[ev.buf].restore_cursor = true end,
})
api.nvim_create_autocmd("BufWinEnter", {
    group = group,
    callback = function()
        if not vim.b.restore_cursor or vim.bo.buftype ~= "" then return end
        if skip[vim.bo.filetype] then vim.cmd("normal! gg") return end
        if fn.line(".") ~= 1 then return end
        local mark, last = fn.line([['"]]), fn.line("$")
        if mark < 1 or mark > last then return end
        local motion = [[g`"]]
        if fn.line("w$") < last then
            local near_end = last - mark <= (fn.line("w$") - fn.line("w0")) / 2 - 1
            motion = near_end and [[G'"<c-e>]] or motion .. "zz"
        end
        vim.cmd("keepjumps normal! " .. motion)
    end,
})

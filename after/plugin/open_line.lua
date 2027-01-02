-- Filetype plugins may re-enable comment leaders. Keep Enter's 'r' flag intact.
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("ManualOpenLine", { clear = true }),
    callback = function(ev)
        vim.bo[ev.buf].formatoptions = vim.bo[ev.buf].formatoptions:gsub("o", "")
    end,
})

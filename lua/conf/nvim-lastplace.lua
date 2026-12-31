-- https://github.com/ethanholz/nvim-lastplace

require("nvim-lastplace").setup(
    {
        lastplace_ignore_buftype = {"quickfix", "nofile", "help"},
        -- Files not to be remembered
        lastplace_ignore_filetype = {"gitcommit", "gitrebase", "svn", "hgcommit"},
        lastplace_open_folds = false, -- Keep restored folds closed at the cursor.
    }
)

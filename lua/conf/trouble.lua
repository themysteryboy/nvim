return {
    focus = true,
    open_no_results = true,
    warn_no_results = false,
    auto_preview = false,
    modes = {
        diagnostics = {
            auto_preview = true,
            preview = { type = "main" },
            win = {
                type = "split",
                position = "left",
                relative = "editor",
                size = 0.30,
                wo = { wrap = true, linebreak = true, breakindent = true },
            },
        },
    },
}

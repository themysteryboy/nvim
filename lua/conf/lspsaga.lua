require("lspsaga").setup({
    ui = {
        border = "single",
    },
    -- 关闭代码操作灯泡（原配置 code_action_lightbulb.enable = false）
    lightbulb = {
        enable = false,
    },
    code_action = {
        num_shortcut = true,
    },
    -- 诊断浮窗内向下/向上滚动（K 改用内置 hover 后，hover 不再走这里）
    scroll_preview = {
        scroll_down = "<C-x>",
        scroll_up = "<C-z>",
    },
})

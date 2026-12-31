-- ============================================================================
-- Using lazy.nvim to manage plugins
-- ============================================================================

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

local plugins = {
    -- ==================== Colorscheme ====================
    {
        "Mofiqul/vscode.nvim",
        priority = 1000, -- default theme, load first
        config = function()
            require("vscode").setup({
                disable_nvimtree_bg = true,
                color_overrides = {
                    vscBack       = "#15191F",
                    vscTabCurrent = "#15191F",
                    vscPopupBack  = "#1A1F26",
                },
                group_overrides = {
                    NvimTreeCursorLine       = { bg = "#1A1F26" },
                    NvimTreeOpenedFolderName = { bg = "#1A1F26" },
                    NvimTreeEndOfBuffer      = { fg = "#1A1F26" },
                },
            })
            vim.cmd.colorscheme("vscode")
        end,
    },

    -- ==================== Files Tree ====================
    {
        "nvim-tree/nvim-tree.lua",
        cmd = { "NvimTreeToggle", "NvimTreeFocus" },
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("conf.nvim-tree")
        end,
    },

    -- ==================== LSP ====================
    "neovim/nvim-lspconfig",
    "hrsh7th/cmp-nvim-lsp",
    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = { "williamboman/mason.nvim" },
        cmd = {
            "Mason", "MasonInstall", "MasonUninstall", "MasonUninstallAll",
            "MasonLog", "MasonUpdate", "LspInstall", "LspUninstall",
        },
        config = function() require("lsp.mason").setup() end,
    },
    {
        "nvimdev/lspsaga.nvim",
        config = function()
            require("conf.lspsaga")
        end,
    },

    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = function()
            return require("conf.trouble")
        end,
        keys = {
            { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Toggle diagnostics panel" },
        },
    },

    -- ==================== Completion ====================
    {
        "hrsh7th/nvim-cmp",
        -- Leave initial UI/LSP work alone, then warm up before normal typing.
        -- InsertEnter still handles immediate input. Searches need no completion.
        event = "InsertEnter",
        init = function()
            vim.api.nvim_create_autocmd("VimEnter", {
                once = true,
                callback = function()
                    if #vim.api.nvim_list_uis() == 0 then return end
                    vim.defer_fn(function()
                        if not package.loaded.cmp and vim.bo.modifiable and vim.bo.buftype == "" then
                            require("cmp")
                        end
                    end, 80)
                end,
            })
        end,
        cmd = "CmpStatus",
        dependencies = {
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "hrsh7th/cmp-nvim-lua",
            "hrsh7th/cmp-calc",
            "saadparwaiz1/cmp_luasnip",
            "L3MON4D3/LuaSnip",
        },
        config = function()
            require("lsp.cmp")
        end,
    },
    {
        "L3MON4D3/LuaSnip",
        cmd = { "LuaSnipUnlinkCurrent", "LuaSnipListAvailable" },
        build = "make install_jsregexp",
    },

    -- ==================== Bufferline ====================
    {
        "akinsho/bufferline.nvim",
        dependencies = { "famiu/bufdelete.nvim", "nvim-tree/nvim-web-devicons" },
        config = function()
            require("conf.bufferline")
        end,
    },

    -- ==================== Statusline ====================
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("conf.statusline")
        end,
    },

    -- ==================== Autopairs ====================
    {
        "windwp/nvim-autopairs",
        config = function()
            require("nvim-autopairs").setup()
        end,
    },

    -- ==================== TODO Comment ====================
    {
        "folke/todo-comments.nvim",
        event = { "BufReadPre", "BufNewFile", "InsertEnter" },
        cmd = { "TodoQuickFix", "TodoLocList", "TodoTelescope", "TodoFzfLua", "TodoTrouble" },
        config = function()
            require("conf.todo-comments")
        end,
    },

    -- ==================== Telescope ====================
    -- 依赖 rg / fd：macOS 上用 brew 安装（brew install ripgrep fd），不再作为插件
    {
        "nvim-telescope/telescope.nvim",
        -- Keep the command and <Plug> mappings, load picker code on use.
        dependencies = { "nvim-lua/plenary.nvim" },
    },

    -- Persistent undo is configured before any file is read.
    {
        "mbbill/undotree",
        cmd = { "UndotreeToggle", "UndotreeHide", "UndotreeShow", "UndotreeFocus", "UndotreePersistUndo" },
        init = function()
            require("conf.undotree")
        end,
    },
    {
        "akinsho/toggleterm.nvim",
        event = "TermOpen",
        cmd = {
            "TermSelect", "TermExec", "TermNew", "ToggleTerm", "ToggleTermToggleAll",
            "ToggleTermSendVisualLines", "ToggleTermSendVisualSelection",
            "ToggleTermSendCurrentLine", "ToggleTermSetName",
        },
        config = function()
            require("conf.toggleterm")
        end,
    },

    -- ==================== Indent line ====================
    {
        "lukas-reineke/indent-blankline.nvim",
        config = function()
            require("conf.indent")
        end,
    },

    -- ==================== Treesitter ====================
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ":TSUpdate"
    },

    -- ==================== Markdown Preview ====================
    {
        "MeanderingProgrammer/render-markdown.nvim",
        cmd = "RenderMarkdown",
        -- Load on the first Markdown buffer without replaying FileType (E31).
        init = function()
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "markdown", once = true,
                callback = function(ev)
                    require("render-markdown.core.manager").attach(ev.buf)
                end,
            })
        end,
        dependencies = { "nvim-tree/nvim-web-devicons" },
    },

    -- =================== Git Preview Line ======================
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile", "BufWritePre", "BufFilePost" },
        cmd = "Gitsigns",
    },
}

require("lazy").setup(plugins)

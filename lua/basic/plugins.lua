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
    { "rebelot/kanagawa.nvim", lazy = true },
    { "folke/tokyonight.nvim", lazy = true },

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
    -- Mason must put its binaries on PATH before the first FileType.
    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = {
            "williamboman/mason.nvim",
            "neovim/nvim-lspconfig",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            require("lsp.mason")
        end,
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
        -- Warm up after the first frame, also cover immediate input.
        event = { "VeryLazy", "InsertEnter", "CmdlineEnter" },
        cmd = "CmpStatus",
        dependencies = {
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "hrsh7th/cmp-cmdline",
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
        dependencies = { "rafamadriz/friendly-snippets" },
    },
    { "onsails/lspkind-nvim", lazy = true },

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

    -- ==================== Remember Last Open Location ====================
    {
        "ethanholz/nvim-lastplace",
        config = function()
            require("conf.nvim-lastplace")
        end,
    },

    -- ==================== Color Highlighting（HEX Color blocks） ====================
    { "RRethy/vim-hexokinase", build = "make hexokinase" },

    -- ==================== Indent line ====================
    {
        "lukas-reineke/indent-blankline.nvim",
        config = function()
            require("conf.indent")
        end,
    },

    -- ==================== Search counting ====================
    {
        "kevinhwang91/nvim-hlslens",
        config = function()
            require("conf.nvim-hlslens")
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
        -- The plugin registers its own FileType callback and default settings.
        dependencies = { "nvim-mini/mini.nvim" },
    },

    -- =================== Git Preview Line ======================
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile", "BufWritePre", "BufFilePost" },
        cmd = "Gitsigns",
    },
}

require("lazy").setup(plugins)

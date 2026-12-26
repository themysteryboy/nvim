-- ============================================================================
-- Status line: lualine.nvim
-- ============================================================================

-- Lualine supplies a small, fixed set of mode names. Format each once.
local mode_labels = {
  n = " NORMAL ", i = " INSERT ", c = " COMMAND ", R = " REPLACE ",
  t = " TERMINAL ", V = " V-LINE ", v = " VISUAL ", ["\22"] = " V-BLOCK ",
}
local function format_mode(mode)
  local label = mode_labels[mode]
  if not label then
    label = " " .. mode:upper() .. " "
    mode_labels[mode] = label
  end
  return label
end

require("lualine").setup({
  options = {
    theme = "dracula",
    component_separators = { left = '', right = '' },
    section_separators = { left = '', right = '' },
    disabled_filetypes = {
      statusline = { "NvimTree", "dashboard", "packer", "alpha" },
    },
    globalstatus = false,
  },
  sections = {
    lualine_a = {
      {
        "mode",
        fmt = function()
          return "  BIF  "
        end,
      },
    },
    lualine_b = {
      {
        "cwd",
        fmt = function()
          -- 直接用 getcwd() 取目录名，避免组件参数在某些环境下为空
          local base = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
          if base == "" then
            base = "~"
          end
          return "󰉋  " .. base .. " "
        end,
      },
    },
    lualine_c = {
      { "filename", file_status = false },
      {
        "diagnostics",
        sources = { "nvim_diagnostic" },
        symbols = { error = " ", warn = " ", hint = "  ", info = " " },
      },
      {
        "diff",
        symbols = { added = "  ", modified = "  ", removed = "  " },
      },
    },
    lualine_x = {
      { "branch", icon = "     " },
    },
    lualine_y = {
      { "location" },
    },
    lualine_z = {
      {
        "mode",
        fmt = format_mode,
      },
    },
  },
})

-- Options for sainnhe's themes. theme.lua picks which colorscheme loads.
local function setup(name)
  local set = function(key, value)
    vim.g[name .. "_" .. key] = value
  end
  set("transparent_background", vim.g.neovide and 0 or 1)
  set("diagnostic_line_highlight", 1)
  set("diagnostic_virtual_text", "colored")
  set("enable_bold", 1)
  set("enable_italic", 1)
  set("better_performance", 1)
end

return {
  {
    "sainnhe/gruvbox-material",
    lazy = true,
    init = function()
      setup("gruvbox_material")
      -- changing bg and border colors
      vim.api.nvim_create_autocmd("ColorScheme", {
        pattern = { "gruvbox-material", "everforest" },
        callback = function()
          for _, group in ipairs({ "FloatBorder", "LspInfoBorder", "NormalFloat" }) do
            vim.api.nvim_set_hl(0, group, { link = "Normal" })
          end
        end,
      })
    end,
  },
  {
    "sainnhe/everforest",
    lazy = true,
    init = function()
      setup("everforest")
    end,
  },
}

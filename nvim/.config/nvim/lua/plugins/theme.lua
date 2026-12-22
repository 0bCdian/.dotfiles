require("config.contrast")

-- Load the plugin spec Omarchy writes for the current theme.
local theme = vim.fn.expand("~/.local/state/omarchy/current/theme")
if not vim.uv.fs_stat(theme .. "/neovim.lua") then
  return { "LazyVim/LazyVim", opts = { colorscheme = "gruvbox-material" } }
end
local colors = table.concat(vim.fn.readfile(theme .. "/colors.toml"), "\n")
vim.o.background = colors:match('mode%s*=%s*"(%a+)"') == "light" and "light" or "dark"
-- Variants set these in their neovim.lua; the rest use sainnhe's defaults.
vim.g.gruvbox_material_background = nil
vim.g.gruvbox_material_foreground = nil
vim.g.everforest_background = nil
local specs = dofile(theme .. "/neovim.lua")
for _, spec in ipairs(specs) do
  -- Loaded before LazyVim (priority 10000) applies the colorscheme. Otherwise
  -- lazy.nvim looks for a plugin that has it, and two have an "everforest".
  if spec[1] ~= "LazyVim/LazyVim" then
    spec.lazy = false
    spec.priority = 10001
  end
end
return specs

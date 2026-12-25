-- Preinstall the plugin of every stock Omarchy theme, pinned in lazy-lock.json,
-- so switching never waits on a download. theme.lua loads the active one.
local specs = {
  -- Omarchy's generated colorscheme, for themes without a plugin of their own
  { "omacom/aether.nvim", branch = "v3", name = "aether", lazy = true },
}
for _, file in ipairs(vim.fn.glob("~/.local/share/omarchy-shell/themes/*/neovim.lua", false, true)) do
  for _, spec in ipairs(dofile(file)) do
    if spec[1] ~= "LazyVim/LazyVim" then
      specs[#specs + 1] = {
        spec[1],
        name = spec.name,
        branch = spec.branch,
        dependencies = spec.dependencies,
        lazy = true,
      }
    end
  end
end
return specs

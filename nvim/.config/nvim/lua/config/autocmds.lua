-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here
vim.api.nvim_create_autocmd("QuitPre", {
  callback = function()
    local snacks_windows = {}
    local floating_windows = {}
    local windows = vim.api.nvim_list_wins()
    for _, w in ipairs(windows) do
      local filetype = vim.api.nvim_get_option_value(
        "filetype",
        { buf = vim.api.nvim_win_get_buf(w) }
      )
      if filetype:match("snacks_") ~= nil then
        table.insert(snacks_windows, w)
      elseif vim.api.nvim_win_get_config(w).relative ~= "" then
        table.insert(floating_windows, w)
      end
    end
    if 1 == #windows - #floating_windows - #snacks_windows then
      -- Should quit, so we close all Snacks windows.
      for _, w in ipairs(snacks_windows) do
        vim.api.nvim_win_close(w, true)
      end
    end
  end,
})

-- Follow Omarchy theme switches: hooks/theme-set.d/neovim sends SIGUSR1.
vim.api.nvim_create_autocmd("Signal", {
  group = vim.api.nvim_create_augroup("omarchy_theme", { clear = true }),
  pattern = "SIGUSR1",
  nested = true, -- so ColorScheme autocmds run
  callback = vim.schedule_wrap(function()
    local file = vim.fn.expand("~/.local/state/omarchy/current/theme/neovim.lua")
    if not vim.uv.fs_stat(file) then
      return
    end
    local loader = require("lazy.core.loader")
    vim.g.colors_name = nil -- or setting 'background' reloads the old theme
    vim.cmd.highlight("clear") -- some themes leave the old one's colors behind
    require("lazy.core.plugin").load() -- reads plugins/theme.lua again
    local colorscheme
    for _, spec in ipairs(dofile(file)) do
      local plugin = require("lazy.core.config").plugins[spec.name or spec[1]:match("[^/]+$")]
      if spec[1] == "LazyVim/LazyVim" then
        colorscheme = spec.opts.colorscheme
      elseif plugin and not plugin._.loaded then
        loader.load(plugin, { cmd = "omarchy theme" })
      elseif plugin and (spec.opts or spec.config) then
        loader.reload(plugin)
      end
      if plugin and spec[1] ~= "LazyVim/LazyVim" then
        -- first in line, since two plugins have a colorscheme named everforest
        vim.opt.rtp:remove(plugin.dir)
        vim.opt.rtp:prepend(plugin.dir)
      end
    end
    local ok, err = pcall(vim.cmd.colorscheme, colorscheme)
    if not ok then
      vim.notify("Theme needs a restart: " .. err, vim.log.levels.WARN)
    end
  end),
})

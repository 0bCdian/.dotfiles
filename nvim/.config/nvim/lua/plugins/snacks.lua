return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  keys = {
    {
      "<leader>e",
      function()
        local explorer = Snacks.picker.get({ source = "explorer" })[1]
        if explorer then
          explorer:close()
        elseif vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
          Snacks.explorer.reveal() -- on the current file, even outside cwd
        else
          Snacks.explorer()
        end
      end,
      desc = "Toggle file explorer",
    },
  },
  opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
    bigfile = { enabled = true },
    dashboard = { enabled = true },
    explorer = { enabled = true, replace_netrw = true },
    indent = {
      enabled = true,
      only_scope = false,
      animate = {
        enabled = false,
      },
      indent = {
        hl = "SnacksIndent",
        -- hl = {
        --   "SnacksIndent1",
        --   "SnacksIndent2",
        --   "SnacksIndent3",
        --   "SnacksIndent4",
        --   "SnacksIndent5",
        --   "SnacksIndent6",
        --   "SnacksIndent7",
        --   "SnacksIndent8",
        -- },
      },
      chunk = {
        enabled = true,
      },
      scope = { enabled = true },
    },
    input = { enabled = true },
    picker = {
      enabled = true,
      sources = {
        explorer = {
          hidden = true, -- else files under dot dirs can't be revealed
          layout = {
            layout = {
              position = "right",
            },
          },
        },
      },
      layouts = {
        sidebar = { position = "right" },
      },
    },
    notifier = { enabled = true },
    quickfile = { enabled = true },
    scope = { enabled = true },
    scroll = {
      enabled = false,
      animate = {
        duration = {
          steps = 100,
          total = 500,
        },
        easing = "linear",
      },
    },
    statuscolumn = {
      enabled = true,
    },
    words = { enabled = true },
  },
}

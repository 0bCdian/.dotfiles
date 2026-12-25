-- Every colorscheme brings its own palette, so raise any text below WCAG AA
-- (4.5:1) once it is applied. Only the lightness changes.
local function luminance(c)
  local l = 0
  for shift, weight in pairs({ [16] = 0.2126, [8] = 0.7152, [0] = 0.0722 }) do
    local x = bit.band(bit.rshift(c, shift), 255) / 255
    l = l + weight * (x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4)
  end
  return l
end

local function contrast(a, b)
  a, b = luminance(a), luminance(b)
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
end

local function readable(fg, surfaces)
  local target = luminance(surfaces[1]) < 0.18 and 255 or 0
  local color = fg
  for step = 0, 50 do
    color = 0
    for _, shift in ipairs({ 16, 8, 0 }) do
      local x = bit.band(bit.rshift(fg, shift), 255)
      color = color + bit.lshift(math.floor(x + (target - x) * step / 50 + 0.5), shift)
    end
    local worst = math.huge
    for _, bg in ipairs(surfaces) do
      worst = math.min(worst, contrast(color, bg))
    end
    if worst >= 4.5 then
      break
    end
  end
  return color
end

-- Lines and fillers, not text.
local decoration = { "NonText", "Whitespace", "EndOfBuffer", "Indent", "Separator", "Border", "VertSplit", "transitional" }

-- Transparent colorschemes show the terminal's background.
local function terminal_background()
  local file = vim.fn.expand("~/.local/state/omarchy/current/theme/colors.toml")
  local ok, lines = pcall(vim.fn.readfile, file)
  local hex = ok and ("\n" .. table.concat(lines, "\n")):match('\nbackground%s*=%s*"#(%x+)"')
  return tonumber(hex or (vim.o.background == "light" and "ffffff" or "000000"), 16)
end

local function fix()
  local background = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg or terminal_background()
  local line = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false }).bg or background
  for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
    local skip = not hl.fg or hl.fg == hl.bg
    for _, word in ipairs(decoration) do
      skip = skip or name:find(word, 1, true) ~= nil
    end
    if not skip then
      local fg = readable(hl.fg, hl.bg and { hl.bg } or { background, line })
      if fg ~= hl.fg then
        hl.fg = fg
        hl.default = nil -- or it would not replace the color
        vim.api.nvim_set_hl(0, name, hl)
      end
    end
  end
end

local group = vim.api.nvim_create_augroup("omarchy_contrast", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = function()
    fix()
    vim.schedule(fix) -- plugins add theirs in their own ColorScheme autocmds
  end,
})
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "LazyLoad",
  callback = vim.schedule_wrap(fix),
})

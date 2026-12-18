-- ============================================================================
--  Hyprland Lua config — ENTRY POINT
-- ----------------------------------------------------------------------------
--  This is the Lua translation of the .conf files in the repo root.
--  It lives in `lua/` so Hyprland does NOT load it automatically.
--  See README.md (repo root) for what Lua is and how to activate this.
--
--  Hyprland loads ~/.config/hypr/hyprland.lua. When you activate this config
--  (README explains how), this file becomes that entry point and pulls in the
--  rest with `require(...)`. In Lua, `require("a.b")` loads the file `a/b.lua`
--  relative to the config directory, runs it once, and caches the result.
-- ============================================================================

-- NOTE on the old `submap = global` catch-all:
-- The original hyprland.conf opened a "global" submap so illogical-impulse's
-- catch-all search binds could work. You have all of those binds commented
-- out, so this Lua version defines every bind at the top level (the default
-- submap) instead — simpler and equivalent for your active binds. If you ever
-- re-enable ii's Super-search binds, recreate the submap with
-- `hl.define_submap("global", function() ... end)`.

-- Defaults (mirrors the `hyprland/` folder)
require("hyprland.env")
require("hyprland.execs")
require("hyprland.general")
require("hyprland.rules")
require("hyprland.keybinds")

-- Custom (mirrors the `custom/` folder — put your own tweaks here)
require("custom.env")
require("custom.execs")
require("custom.general")
require("custom.rules")
require("custom.keybinds")

-- Omarchy's per-workspace layouts (tiling / floating / scrolling), which the
-- bar's layout button and omarchy-hyprland-workspace-layout-toggle call through
-- o.workspace_mode. Only this module: the rest of omarchy's config isn't loaded.
package.path = os.getenv("HOME") .. "/.local/share/omarchy-shell/?.lua;" .. package.path
require("default.hypr.workspace-layouts")

-- nwg-displays support (generated files)
require("workspaces")
require("monitors")

-- After monitors.lua so nwg-displays regenerating it can't re-enable VRR on the BenQ (workspace animation judder).
hl.monitor({ output = "DP-1", mode = "3840x2560@119.99", position = "2560x0", scale = 1.6, vrr = 0 })

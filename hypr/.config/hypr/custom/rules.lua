-- custom/rules.lua  (translated from custom/rules.conf)
-- Put your custom window / layer / workspace rules here. Example:
--   hl.window_rule({ match = { class = "^(mpv)$" }, float = true })
-- Window rules:    https://wiki.hypr.land/Configuring/Window-Rules/
-- Workspace rules: https://wiki.hypr.land/Configuring/Workspace-Rules/

-- Calculators (GNOME Calculator, Qalculate) look awful tiled.
hl.window_rule({ match = { class = "(?i).*(calculator|qalculate).*" }, float = true, center = true })
hl.window_rule({ match = { title = "Tensaku" }, float = true, center = true })

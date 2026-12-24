-- custom/general.lua  (translated from custom/general.conf)
-- Put general settings overrides here. They run AFTER hyprland/general.lua,
-- so anything you set wins. Example:
--   hl.config({ general = { gaps_in = 8 } })
-- Every variable: https://wiki.hypr.land/Configuring/Variables/
hl.config({

	decoration = {
		blur = {
			enabled = true,
		},

		shadow = {
			enabled = true,
			-- Dark and cast down-right, after worm/picom. Floating windows only:
			-- rules.lua sets no_shadow on tiled ones.
			range = 70,
			offset = "0 0",
			render_power = 4,
			color = "rgba(00000033)",
			color_inactive = "rgba(00000000)",
		},

		dim_inactive = true,
		dim_strength = 0.1,
		dim_special = 0.5,
		active_opacity = 1,
		inactive_opacity = 0.95,
	},
	misc = {
		animate_manual_resizes = true,
	},
	xwayland = {
		force_zero_scaling = true,
	},
})

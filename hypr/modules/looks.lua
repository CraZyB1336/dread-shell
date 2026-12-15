-- Cursor theme
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")

hl.config({
	misc = {
		force_default_wallpaper = 0,
		background_color = 0x000000,
		allow_session_lock_restore = true,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		focus_on_activate = true,
	},
	general = {
		gaps_out = 12,
	},
	decoration = {
		shadow = {
			enabled = true,
			range = 16,
			color = 0xe6000000,
		}
	},
	["general.resize_on_border"] = true,
})

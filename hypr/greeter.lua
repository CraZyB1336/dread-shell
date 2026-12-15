-- Bare Hyprland for the login screen.
--
-- greetd runs `dread-login-session`, which starts Hyprland with this config as
-- the `greeter` user. It is deliberately standalone (no `require` of the
-- modules next to it): the greeter user only ever sees the copy of this file in
-- the Nix store, so it cannot pull in the rest of the config.
--
-- The only job here is to be a quiet background and launch the greeter.

hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")

hl.config({
	misc = {
		force_default_wallpaper = 0,
		background_color = 0x000000,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
	},
	animations = {
		enabled = false,
	},
	general = {
		border_size = 0,
		gaps_in = 0,
		gaps_out = 0,
	},
	decoration = {
		shadow = {
			enabled = false,
		},
	},
	-- Keep this in sync with modules/input.lua, otherwise passwords typed here
	-- land on a different layout than the one used in the session.
	input = {
		kb_layout = "no",
		kb_variant = ",qwerty",
		touchpad = {
			natural_scroll = true,
		},
	},
})

hl.monitor({
	output = "";
	mode = "preferred";
	position = "auto";
	scale = "1";
})

-- Escape hatch: drops back to greetd, which restarts the greeter.
hl.bind("SUPER + SHIFT + E", hl.dsp.exit())

hl.on("hyprland.start", function()
	hl.exec_cmd("dread-login")
end)

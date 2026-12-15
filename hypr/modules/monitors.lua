-- Change your monitor settings
-- Use `hyprctl monitors all` to see all monitors


--hl.monitor({
	--output = "DP-2";
	--mode = "1920x1080@6144.00Hz";
	--position = "auto";
	--scale = "0.83";
--})

hl.monitor({
	output = "";
	mode = "preferred";
	position = "auto";
	scale = "1";
	-- mirror = "eDP-1";
})

hl.monitor({
	output = "HDMI-A-1";
	mode = "preferred";
	position = "auto-up";
	scale = "1";
	-- mirror = "eDP-1";
})

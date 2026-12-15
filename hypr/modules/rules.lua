-- Layerrules
hl.layer_rule({
    match = { namespace = "^(shell:wifi-menu|shell:bar|shell:popup|shell:notificationPopup)$" },
    no_anim = true,
})

-- Windowrules
hl.window_rule({
    match = { class = ".*" },
    border_size = 1,
    border_color = "rgb(351010) rgb(351010)",
    opacity = "1.0 0.8",
    rounding = 8,
    rounding_power = 10,
})

hl.window_rule({
    match = { class = "firefox" },
    opacity = "1.0 1.0",
})

-- Per-window opacity toggle (SUPER + O on the focused window)
hl.window_rule({
    match = { tag = "opaque" },
    opacity = "1.0 1.0",
})

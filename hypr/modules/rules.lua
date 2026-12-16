-- Layerrules
hl.layer_rule({
    match = { namespace = "^(shell:wifi-menu|shell:bar|shell:popup|shell:notificationPopup)$" },
    no_anim = true,
})

-- Windowrules
hl.window_rule({
    match = { class = ".*" },
    border_size = 1,
    border_color = "rgb(255,255,255)",
    opacity = "1.0 0.8",
})

hl.window_rule({
    match = { class = "firefox" },
    opacity = "1.0 1.0",
})
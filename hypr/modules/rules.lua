-- Layerrules
hl.layer_rule({
    match = { namespace = "^(dread-*)$" },
    no_anim = true,
})

-- Windowrules
hl.window_rule({
    match = { class = ".*" },
    border_size = 1,
    border_color = "rgba(656565ff)",
    rounding = 8,
    opacity = "1.0 0.8",
})

hl.window_rule({
    match = { class = "firefox" },
    opacity = "1.0 1.0",
})
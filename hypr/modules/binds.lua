require("modules/util")

-- Closing Windows
hl.bind("SUPER + C", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + C", hl.dsp.window.kill())

-- Hyprland + Quickshell
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind("SUPER + BAR", hl.dsp.exec_cmd("pkill quickshell || dread-shell"))

-- Lock screen: the login screen again, this time authenticating through PAM.
-- hl.bind("SUPER + L", hl.dsp.exec_cmd("dread-login --lock"))
hl.bind("SUPER + L", hl.dsp.exec_cmd("qs --no-duplicate -p ~/Projects/dread-shell/quickshell/greeter/greeter.qml"))

-- Applications
hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty")) -- Kitty Terminal
hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd("code")) -- VSCode
hl.bind("SUPER + SHIFT + N + Q", hl.dsp.exec_cmd("code ~/.nixos-config")) -- NixOS Config
hl.bind("SUPER + SHIFT + H + Q", hl.dsp.exec_cmd("code ~/Projects/dread-shell")) -- Hyprland + Quickshell Config
hl.bind("SUPER + W", hl.dsp.exec_cmd("pkill wofi || wofi --show drun"))

-- Screenshot
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("grim -g \"$(slurp)\" -"))

-- Quickshell Globals
-- hl.bind("XF86MonBrightnessUp", hl.dsp.global("quickshell:brightnessUp"), { locked = true; })
-- hl.bind("XF86MonBrightnessDown", hl.dsp.global("quickshell:brightnessDown"), { locked = true; })
-- hl.bind("XF86AudioRaiseVolume", hl.dsp.global("quickshell:volumeUp"), { locked = true; })
-- hl.bind("XF86AudioLowerVolume", hl.dsp.global("quickshell:volumeDown"), { locked = true; })
-- hl.bind("XF86AudioMute", hl.dsp.global("quickshell:volumeMute"), { locked = true;  })
hl.bind("SUPER + E", hl.dsp.global("dread:app-library"))

-- Windows
hl.bind("SUPER + P", hl.dsp.window.pseudo())

-- Window + Mouse Interaction
hl.config({
    binds = {
        drag_threshold = 75
    },
})

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:272", hl.dsp.window.float(), { mouse = true, dragging = true })

-- Focus
local directions = {"left", "right", "up", "down"}
for i = 1, #directions do
    hl.bind("SUPER + " .. directions[i], hl.dsp.focus({ direction = directions[i] }))
end

-- Workspaces
local WORKSPACE_AMOUNT = 10
for i = 1, WORKSPACE_AMOUNT do
    local key = i % 10
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

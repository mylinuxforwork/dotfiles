local gradient_file = os.getenv("HOME") .. "/.cache/ml4w/hyprland-dotfiles/wallpaper-gradient.lua"
local ok, gradient = pcall(dofile, gradient_file)
local active_colors = (ok and gradient) or {primary, on_primary}

hl.config({
    general = {
        gaps_in  = 10,
        gaps_out = 16,
        border_size = 1,
        col = {
            active_border   = { colors = active_colors, angle = 90 },
            inactive_border = on_primary,
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    }
})
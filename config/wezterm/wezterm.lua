-- Pull in the wezterm API
local wezterm = require("wezterm")

-- This table will hold the configuration.
local config = wezterm.config_builder()

config.font = wezterm.font_with_fallback {
  "JetBrains Mono",
  "FiraCode Nerd Font Mono",
  "Fira Code",
  "MesloLGS NF",
  "Droid Sans Mono",
  "monospace"
}
config.font_size = 12.0

-- Terminal palette (must match config/alacritty/alacritty.toml exactly)
config.colors = {
  foreground = "#d4be98",
  background = "#282828",
  cursor_bg = "#d4be98",
  cursor_fg = "#282828",
  selection_bg = "#3c3836",
  selection_fg = "#d4be98",
  ansi = { "#3c3836", "#ea6962", "#a9b665", "#d8a657", "#7daea3", "#d3869b", "#89b482", "#d4be98" },
  brights = { "#928374", "#ea6962", "#a9b665", "#d8a657", "#7daea3", "#d3869b", "#89b482", "#d4be98" },
  tab_bar = {
    active_tab = { bg_color = "#d8a657", fg_color = "#282828" },
    inactive_tab = { bg_color = "#3c3836", fg_color = "#d4be98" },
  },
}

config.window_background_opacity = 0.85
config.window_padding = { left = 12, right = 12, top = 12, bottom = 12 }
config.scrollback_lines = 3023
config.default_cursor_style = "BlinkingBlock"
config.cursor_blink_rate = 500
config.cursor_blink_ease_in = "Constant"
config.cursor_blink_ease_out = "Constant"
config.audible_bell = "Disabled"
config.keys = {
  { key = "n", mods = "CTRL|SHIFT", action = wezterm.action.SpawnWindow },
  { key = "Enter", mods = "SHIFT", action = wezterm.action.SendString("\n") },
}
-- config.enable_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true

config.window_decorations = "NONE"

-- and finally, return the configuration to wezterm
return config
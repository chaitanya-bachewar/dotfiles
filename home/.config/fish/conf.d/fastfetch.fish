# Suzume Fastfetch welcome screen
# Launch only in interactive Kitty windows

if status --is-interactive; and set -q KITTY_WINDOW_ID
    fastfetch --config ~/.config/fastfetch/working-config.jsonc
end

#!/usr/bin/env bash
# Tokyo Night — theme color definitions
# Sourced by apply-theme.sh

THEME_NAME="tokyonight"

# Browser: apply-theme copies browser.flags → hypr/browser.flags; launch-browser.sh applies them to Brave.
# HYPR_BROWSER_BIN: first binary tried (e.g. brave). Drun uses launch-browser.sh via ~/.local brave-browser.desktop.
HYPR_BROWSER_BIN="brave"
# GTK theme — switch to a proper TN GTK theme if you install one
# e.g. https://github.com/Fausto-Korpsvart/Tokyo-Night-GTK-Theme
GTK_THEME="Adwaita-dark"
GTK_COLOR_SCHEME="prefer-dark"

# Hyprland live-update values (hyprctl keyword)
HYPR_ACTIVE_BORDER="rgba(7aa2f7ee) rgba(bb9af7ee) 45deg"
HYPR_INACTIVE_BORDER="rgba(565f89aa)"
HYPR_SHADOW="rgba(1a1a1aee)"

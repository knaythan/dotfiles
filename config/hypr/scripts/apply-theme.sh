#!/usr/bin/env bash
# apply-theme.sh — switch the unified desktop theme
# Usage: apply-theme.sh [theme-name]   (default: tokyonight)
#
# Each app reads a fixed “active” file; this script copies the selected theme’s
# sources into those paths (no symlinks for themed assets).
#
# Adding a new theme:
#   mkdir ~/.config/hypr/themes/<name>
#   Copy the tokyonight/ files and edit values. Required fragments:
#     colors.sh  hypr.conf  waybar-colors.css  waybar-media-progress.env  alacritty.toml  ghostty.theme
#     rofi.rasi  hyprlock.conf  (+ swayosd.css, browser.flags, applications/*.desktop.in as needed)
#   Run: apply-theme.sh <name>

set -euo pipefail

THEMES_DIR="$HOME/.config/hypr/themes"
THEME="${1:-tokyonight}"
THEME_DIR="$THEMES_DIR/$THEME"

if [[ ! -d "$THEME_DIR" ]]; then
    echo "Error: theme '$THEME' not found at $THEME_DIR" >&2
    echo "Available themes: $(ls "$THEMES_DIR" | grep -v '^active$' | tr '\n' ' ')" >&2
    exit 1
fi

# shellcheck source=/dev/null
source "$THEME_DIR/colors.sh"

# GTK ini must match gsettings color-scheme (Tokyo Day = light, Tokyo Night = dark). Always forcing
# gtk-application-prefer-dark-theme=true breaks Brave “device theme” and other GTK apps.
case "${GTK_COLOR_SCHEME:-prefer-dark}" in
  prefer-light) GTK_APPLICATION_PREFER_DARK=false ;;
  *)            GTK_APPLICATION_PREFER_DARK=true ;;
esac

# Replace real files (remove symlinks left from older apply-theme that used ln -s).
_install_file() {
    local src=$1 dest=$2
    mkdir -p "$(dirname "$dest")"
    rm -f "$dest"
    cp "$src" "$dest"
}

echo "Applying theme: $THEME"

# ── 1. Hyprland color fragment ────────────────────────────────────────────────
ACTIVE_DIR="$THEMES_DIR/active"
if [[ -L "$ACTIVE_DIR" ]]; then
    rm -f "$ACTIVE_DIR"
fi
mkdir -p "$ACTIVE_DIR"
cp "$THEME_DIR/hypr.conf" "$ACTIVE_DIR/hypr.conf"

# ── 2. Hyprland live update ───────────────────────────────────────────────────
if command -v hyprctl &>/dev/null && hyprctl version &>/dev/null 2>&1; then
    hyprctl keyword general:col.active_border   "$HYPR_ACTIVE_BORDER"
    hyprctl keyword general:col.inactive_border "$HYPR_INACTIVE_BORDER"
    hyprctl keyword decoration:shadow:color     "$HYPR_SHADOW"
fi

# ── 3. Waybar ─────────────────────────────────────────────────────────────────
_install_file "$THEME_DIR/waybar-colors.css" "$HOME/.config/waybar/colors.css"
if [[ -f "$THEME_DIR/waybar-media-progress.env" ]]; then
    _install_file "$THEME_DIR/waybar-media-progress.env" "$HOME/.config/waybar/media-progress-colors.env"
fi

# ── 3b. SwayOSD ───────────────────────────────────────────────────────────────
if [[ -f "$THEME_DIR/swayosd.css" ]]; then
    _install_file "$THEME_DIR/swayosd.css" "$HOME/.config/swayosd/style.css"
fi

# ── 4. Alacritty ─────────────────────────────────────────────────────────────
_install_file "$THEME_DIR/alacritty.toml" "$HOME/.config/alacritty/themes/active.toml"

# ── 5. Ghostty ───────────────────────────────────────────────────────────────
# Theme name “active” → ~/.config/ghostty/themes/active (Ghostty loads themes/ first)
if [[ -f "$THEME_DIR/ghostty.theme" ]]; then
    _install_file "$THEME_DIR/ghostty.theme" "$HOME/.config/ghostty/themes/active"
    GHOSTTY_CFG="$HOME/.config/ghostty/config.ghostty"
    if [[ -f "$GHOSTTY_CFG" ]]; then
        if grep -q '^theme = ' "$GHOSTTY_CFG"; then
            sed -i 's/^theme = .*/theme = active/' "$GHOSTTY_CFG"
        else
            printf '\ntheme = active\n' >> "$GHOSTTY_CFG"
        fi
    fi
else
    echo "Note: no ghostty.theme in $THEME — Ghostty left unchanged." >&2
fi

# ── 6. Hyprlock ──────────────────────────────────────────────────────────────
_install_file "$THEME_DIR/hyprlock.conf" "$HOME/.config/hypr/hyprlock.conf"

# ── 7. Rofi ──────────────────────────────────────────────────────────────────
_install_file "$THEME_DIR/rofi.rasi" "$HOME/.local/share/rofi/themes/active.rasi"

# ── 8. GTK ───────────────────────────────────────────────────────────────────
_write_gtk_settings() {
    mkdir -p "$(dirname "$1")"
    cat > "$1" <<EOF
[Settings]
gtk-theme-name=$GTK_THEME
gtk-application-prefer-dark-theme=$GTK_APPLICATION_PREFER_DARK
gtk-font-name=JetBrains Mono 11
gtk-cursor-theme-name=default
gtk-cursor-theme-size=24
gtk-icon-theme-name=hicolor
EOF
}
_write_gtk_settings "$HOME/.config/gtk-3.0/settings.ini"
_write_gtk_settings "$HOME/.config/gtk-4.0/settings.ini"

if command -v gsettings &>/dev/null; then
    gsettings set org.gnome.desktop.interface color-scheme  "$GTK_COLOR_SCHEME" 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme     "$GTK_THEME"        2>/dev/null || true
fi

# ── 9. Brave / Chrome / Chromium ─────────────────────────────────────────────
HYPR_CFG="$HOME/.config/hypr"
CFG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

# Brave reads $XDG_CONFIG_HOME/brave-flags.conf on startup (one flag per line). Sync themed
# flags there so any launcher picks them up; hypr/browser.flags stays a human-readable copy.
_sync_brave_flags_conf() {
    local src=$1
    local dest="$CFG_HOME/brave-flags.conf"
    rm -f "$dest"
    [[ -f "$src" ]] || return 0
    local tmp
    tmp="$(mktemp)"
    while IFS= read -r line || [[ -n "$line" ]]; do
        line="${line%%#*}"
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"
        [[ -z "$line" ]] && continue
        printf '%s\n' "$line" >>"$tmp"
    done <"$src"
    if [[ -s "$tmp" ]]; then
        mv "$tmp" "$dest"
    else
        rm -f "$tmp"
    fi
}

if [[ -f "$THEME_DIR/browser.flags" ]]; then
    cp "$THEME_DIR/browser.flags" "$HYPR_CFG/browser.flags"
    _sync_brave_flags_conf "$THEME_DIR/browser.flags"
else
    rm -f "$HYPR_CFG/browser.flags" "$CFG_HOME/brave-flags.conf"
fi
printf '%s\n' "${HYPR_BROWSER_BIN:-brave}" >"$HYPR_CFG/browser.pref"

_install_desktop_in() {
    local base=$1
    [[ -f "$THEME_DIR/applications/${base}.desktop.in" ]] || return 0
    mkdir -p "$HOME/.local/share/applications"
    sed "s#@HYPR_CONFIG@#$HYPR_CFG#g" "$THEME_DIR/applications/${base}.desktop.in" \
        >"$HOME/.local/share/applications/${base}.desktop"
}
_install_desktop_in brave-browser
_install_desktop_in google-chrome
if command -v update-desktop-database &>/dev/null; then
    update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

if [[ -x "$HOME/.config/hypr/scripts/start-top-bar.sh" ]]; then
    bash "$HOME/.config/hypr/scripts/start-top-bar.sh" 2>/dev/null || true
elif [[ -x "$HOME/.config/waybar/scripts/reload-waybar.sh" ]]; then
    bash "$HOME/.config/waybar/scripts/reload-waybar.sh" 2>/dev/null || true
fi

echo "Done."
echo "  • Hyprland borders:  live (colors: themes/active/hypr.conf)"
echo "  • Top bar:           ~/.config/waybar/colors.css; restart via start-top-bar.sh or reload-waybar.sh"
echo "  • SwayOSD:           ~/.config/swayosd/style.css (restart swayosd-server if needed)"
echo "  • Alacritty:         ~/.config/alacritty/themes/active.toml"
echo "  • Ghostty:           ~/.config/ghostty/themes/active  (theme = active)"
echo "  • Hyprlock / Rofi:   ~/.config/hypr/hyprlock.conf, ~/.local/share/rofi/themes/active.rasi"
echo "  • GTK apps:          restart to pick up changes"
echo "  • Browser:           ~/.config/brave-flags.conf (themed); quit Brave fully, then reopen"

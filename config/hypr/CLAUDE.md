# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a [Hyprland](https://hyprland.org/) Wayland compositor configuration for a multi-monitor laptop/dock setup. Primary config is `hyprland.conf` at repo root (Waybar + Tokyo themes via `apply-theme.sh`).

## Applying Changes

Hyprland config changes apply immediately without restarting:
```bash
hyprctl reload
```

Restart Waybar:
```bash
bash ~/.config/hypr/scripts/start-top-bar.sh
```

**SUPER+T** = dwindle `togglesplit`.

Test a script directly:
```bash
bash scripts/<script-name>.sh
```

## Architecture

### hyprland.conf

Single `hyprland.conf`: sources `themes/active/hypr.conf`, then monitors, variables, autostart (`exec` → `start-top-bar.sh`), look and feel, input, keybindings, window rules.

### scripts/

| Script | Purpose |
|--------|---------|
| `dock-monitors.sh` | Listens to Hyprland IPC via `socat` for monitor hotplug events; disables `eDP-1` when `DP-3` connects, re-enables on disconnect |
| `start-top-bar.sh` | Stops any QuickShell leftovers, then starts Waybar via `reload-waybar.sh` |
| `launch-bluetui.sh` | `rfkill unblock bluetooth` then runs `bluetui` in Ghostty |
| `launch-nmtui.sh` | `rfkill unblock wifi` then runs `nmtui` in Ghostty |
| `launch-wiremix.sh` | Runs `wiremix` in Ghostty |

### Keybinding conventions

- Primary modifier: `SUPER`
- TUI launchers use `SUPER SHIFT` (N=WiFi, B=Bluetooth, A=audio)
- Workspace switching: `SUPER 1-0`; move window: `SUPER SHIFT 1-0`
- Focus movement: `SUPER h/j/k/l` or arrow keys

## Key Dependencies

`hyprctl`, `waybar`, `hyprpaper`, `ghostty`, `alacritty`, `rofi`, `cliphist`, `socat`, `rfkill`, `bluetui`, `nmtui`, `wiremix`, `playerctl`, `brightnessctl`, `jq`, `swayosd`

## Known Gaps

- `lid.sh` is referenced in the lid-switch binding but does not exist in `scripts/`
- Waybar config lives at `~/.config/waybar/` (separate repo/directory)
- Wallpaper config lives at `~/.config/hypr/hyprpaper.conf` (not present — likely auto-generated or external)

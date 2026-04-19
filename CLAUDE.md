# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This repository is **`~/dotfiles`**. `~/.config/hypr`, `~/.config/waybar`, and the other managed trees are symlinks into `~/dotfiles/config/…` (see `install.sh`). Edit files in **`~/dotfiles/config/`** and commit here.

This is a [Hyprland](https://hyprland.org/) Wayland compositor configuration for a multi-monitor laptop/dock setup. All files live under `~/.config/hypr/` (i.e. `/home/nayte/.config/hypr/`). The primary config is `~/.config/hypr/hyprland.conf` with helper shell scripts in `~/.config/hypr/scripts/`.

Additional related configs managed here:
- `~/.config/hypr/hypridle.conf` — idle daemon (hypridle)
- `~/.config/hypr/hyprlock.conf` — lock screen (hyprlock)
- `~/.config/waybar/` — Waybar status bar (separate directory)

## Applying Changes

Hyprland config changes apply immediately without restarting:
```bash
hyprctl reload
```

Hyprland settings: `~/.config/hypr/hyprland.conf` (also sources `themes/active/hypr.conf`). **SUPER+T** = dwindle `togglesplit`.

Restart Waybar:
```bash
bash ~/.config/hypr/scripts/start-top-bar.sh
```

Waybar-only reload:
```bash
bash ~/.config/waybar/scripts/reload-waybar.sh
```

Test a script directly:
```bash
bash ~/.config/hypr/scripts/<script-name>.sh
```

Apply a theme (tokyonight or tokyoday):
```bash
bash ~/.config/hypr/scripts/apply-theme.sh [theme-name]
```

## Architecture

### hyprland.conf

`~/.config/hypr/hyprland.conf` holds the full Hyprland config. Sections run roughly in this order:

1. **Theme source** — `source = ~/.config/hypr/themes/active/hypr.conf` (copied by `apply-theme.sh`)
2. **Variables** — `$terminal` (ghostty), `$fileManager` (yazi), `$menu`/`$window` (rofi), `$browser`, TUI launchers, `$swayosd`
3. **Autostart** — in `hyprland.conf`. Top bar: deferred `exec` → `start-top-bar.sh`.
4. **Look & feel** — colors from active theme, dwindle layout, rounding, blur, inactive opacity 0.75, Tokyo Night-style borders
5. **Input** — US keyboard, `caps:escape`, flat accel, 3-finger horizontal gesture for workspace switching
6. **Keybindings** (`bind`) — `SUPER` as primary modifier, vim-style hjkl focus/move, `CTRL+B` for browser
7. **Window rules** — suppress maximize, XWayland drag fix, floating TUI launchers (Wiremix/Nmtui/Bluetui/Calendar at 800×500 centered), `tui.SpotifyPlayer` tiled
8. **Lid switch** — `bindl` on `Lis Switch` calls `~/.config/hypr/scripts/lid.sh`

### Monitors

- `eDP-1` — internal laptop display (auto config, disabled when dock connected)
- `DP-3` — external 2560×1440 @ 240 Hz

### scripts/

All scripts live at `~/.config/hypr/scripts/`.

| Script | Purpose |
|--------|---------|
| `apply-theme.sh` | Switches the unified desktop theme; copies selected theme files to `themes/active/`, writes browser flags, reloads Hyprland/Waybar/SwayOSD |
| `dock-monitors.sh` | Listens on Hyprland IPC (socket2) for monitor hotplug events; disables `eDP-1` when `DP-3` connects, re-enables on disconnect |
| `start-top-bar.sh` | Stops QuickShell if present, then starts Waybar via `reload-waybar.sh` |
| `launch-bluetui.sh` | `rfkill unblock bluetooth` then runs `bluetui` in Ghostty (`tui.Bluetui` class) |
| `launch-browser.sh` | Launches Brave (or Chromium fallback) with flags from `~/.config/brave-flags.conf` (written by `apply-theme.sh`) |
| `launch-calendar.sh` | Opens `lvsk-calendar` in a centered floating Ghostty window (`tui.Calendar` class) |
| `launch-cliphist.sh` | Clipboard history picker via cliphist + rofi with image thumbnail support |
| `launch-nmtui.sh` | `rfkill unblock wifi` then runs `nmtui` in Ghostty (`tui.Nmtui` class) |
| `launch-powermenu.sh` | Power menu (lock/suspend/hibernate/reboot/shutdown) via rofi, Tokyo Night themed |
| `launch-spotify-player.sh` | Opens `spotify_player` TUI in Ghostty (`tui.SpotifyPlayer`), moves window to active workspace |
| `launch-wiremix.sh` | Runs `wiremix` in Ghostty (`tui.Wiremix` class) |
| `retile-workspace.sh` | Rebuilds the dwindle BSP tree on the active workspace by staging windows on a throwaway workspace and moving them back |
| `swayosd-wrapped.sh` | SwayOSD wrapper for volume/brightness OSD |
| `tui-focus-tile.sh` | Background daemon that auto-tiles floating TUI windows (Wiremix/Nmtui/Bluetui/Calendar) when they lose focus |

### Theme system

Themes live under `~/.config/hypr/themes/` (`tokyonight/`, `tokyoday/`). Each theme directory contains:
- `hypr.conf` — Hyprland colors/variables
- `hyprlock.conf` — lock screen colors
- `ghostty.theme`, `alacritty.toml`, `rofi.rasi` — terminal/launcher theming
- `waybar-colors.css`, `waybar-media-progress.env` — Waybar color overrides
- `swayosd.css` — SwayOSD styling
- `colors.sh`, `browser.flags`, `applications/` — misc per-theme overrides

`apply-theme.sh` copies the selected theme into `themes/active/` and reloads all relevant components.

### waybar/scripts/

| Script | Purpose |
|--------|---------|
| `reload-waybar.sh` | Kills Waybar, waits for Hyprland IPC socket, restarts via `setsid`; invoked from `hyprland.conf` `exec` and after theme apply |

### Keybinding conventions

- Primary modifier: `SUPER`
- Browser: `CTRL+B`
- TUI launchers: `SUPER SHIFT N` (WiFi), `SUPER SHIFT B` (Bluetooth), `SUPER SHIFT A` (audio)
- Spotify TUI: `SUPER A`
- Workspace switching: `SUPER 1-0`; move window: `SUPER SHIFT 1-0`
- Focus movement: `SUPER h/j/k/l`; move windows: `SUPER SHIFT h/j/k/l`
- Clipboard: `SUPER V`
- Power menu: `SUPER SHIFT P`; lock: `SUPER Escape`

## Agent Workflow

This section governs how the agent must behave after making any change. Follow this order strictly — do not skip steps.

### Step 1 — Verify (before talking to the user)

After making changes, check for errors silently:

- Run `hyprctl reload` and check for parse errors in the output.
- If the change touched a Hypr script, run `bash -n ~/.config/hypr/scripts/<script>.sh` to syntax-check it; Waybar helpers live under `~/.config/waybar/scripts/`.
- If there are errors, fix them and re-verify. Do not report back to the user until the config loads cleanly. Do not commit with errors present.

### Step 2 — Check with the user

Once the config loads without errors, summarize what was changed and ask the user to confirm the result is acceptable (e.g., "does this fix the issue?"). Wait for an explicit response.

**If the user accepts** → proceed to Step 3.

**If the user does not accept** (the problem is not fixed or a new issue appeared):
1. Revert all changes made in this session (`git checkout -- <files>` or manually restore).
2. Start a new chat. Open the new chat with a concise summary covering:
   - What was originally requested
   - What was tried and what changed
   - Why it did not work / what the failure was
3. Work from that failure context in the new chat. Do not re-attempt the same approach without a different strategy.

### Step 3 — Commit (working state only)

Git commits are used exclusively to snapshot known-working states of **`~/dotfiles`**. Only commit after the user has confirmed the change is acceptable.

- Stage only the files that were modified for this change.
- Write a short, descriptive commit message explaining what changed and why.
- Do not commit broken configs, work-in-progress states, or changes the user has not approved.
- Do not amend previous commits — always create a new commit.

```bash
cd ~/dotfiles
git add config/hypr/hyprland.conf  # (or whichever files changed)
git commit -m "short description of what changed"
```

## Key Dependencies

`hyprctl`, `waybar`, `hyprpaper`, `hypridle`, `hyprlock`, `ghostty`, `rofi`, `cliphist`, `socat`, `rfkill`, `bluetui`, `nmtui`, `wiremix`, `spotify_player`, `lvsk-calendar`, `playerctl`, `brightnessctl`, `jq`, `swayosd`, `setsid`, `yazi`, `brave`

## Known Gaps

- `lid.sh` is referenced in the lid-switch bindings but does not exist in `~/.config/hypr/scripts/`
- Waybar config lives at `~/.config/waybar/` (separate directory, not under `hypr/`)
- Wallpaper config at `~/.config/hypr/` is managed externally (hyprpaper auto-generates or loads from another source)

#!/usr/bin/env bash
# Symlink XDG config packages and home files from this repo into place.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

mkdir -p "$CONFIG"

link_config_dir() {
	local name="$1"
	local target="$CONFIG/$name"
	local src="$ROOT/config/$name"

	[[ -d "$src" ]] || return 0

	if [[ -L "$target" ]]; then
		rm "$target"
	elif [[ -e "$target" ]]; then
		local bak="${target}.bak.$(date +%s)"
		echo "Backing up existing $target -> $bak"
		mv "$target" "$bak"
	fi

	ln -sfn "$src" "$target"
	echo "Linked $name -> $src"
}

for pkg in alacritty fastfetch ghostty gtk-3.0 gtk-4.0 hypr lvsk-calendar nvim pulse rofi session swaync swayosd waybar; do
	link_config_dir "$pkg"
done

if [[ -f "$ROOT/home/.tmux.conf" ]]; then
	if [[ -L "$HOME/.tmux.conf" ]]; then
		rm "$HOME/.tmux.conf"
	elif [[ -f "$HOME/.tmux.conf" ]]; then
		mv "$HOME/.tmux.conf" "$HOME/.tmux.conf.bak.$(date +%s)"
	fi
	ln -sfn "$ROOT/home/.tmux.conf" "$HOME/.tmux.conf"
	echo "Linked ~/.tmux.conf"
fi

if [[ -f "$ROOT/AGENTS.md" ]]; then
	ln -sfn "$ROOT/AGENTS.md" "$CONFIG/AGENTS.md"
	echo "Linked $CONFIG/AGENTS.md"
fi
if [[ -f "$ROOT/CLAUDE.md" ]]; then
	ln -sfn "$ROOT/CLAUDE.md" "$CONFIG/CLAUDE.md"
	echo "Linked $CONFIG/CLAUDE.md"
fi

echo "Done. Config paths under $CONFIG now point into $ROOT"

#!/bin/sh
# spotify_player is a terminal UI; must run inside Ghostty (same pattern as launch-wiremix.sh).
# OSC 0 sets window title so media player / taskbar icon targets this window correctly.
exec ghostty --class=tui.SpotifyPlayer -e sh -c 'echo -ne "\e]0;spotify_player\a"; exec spotify_player'

#!/bin/bash

killall waybar
sleep 1
hyprctl dispatch exec waybar

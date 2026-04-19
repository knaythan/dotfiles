#!/bin/bash
 
# Get the active window address
address=$(hyprctl activewindow -j 2>/dev/null | jq -r '.address')
 
if [ -z "$address" ] || [ "$address" = "null" ]; then
    exit 1
fi
 
# Toggle opacity override using windowrulev2
# We use a tag to track which windows have the override
tag="opacity_override"
 
# Check if this window already has our tag
has_tag=$(hyprctl clients -j | jq -r ".[] | select(.address == \"$address\") | .tags | contains([\"$tag\"])")
 
if [ "$has_tag" = "true" ]; then
    # Remove the override by removing the rule
    hyprctl keyword windowrulev2 "tag -$tag,address:$address"
else
    # Add the override
    hyprctl keyword windowrulev2 "tag +$tag,address:$address"
    hyprctl keyword windowrulev2 "opacity 1.0 override,tag:$tag"
fi
 

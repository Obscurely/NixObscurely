#!/usr/bin/env sh
# Mod+F9: toggle HDR on DP-1 via hdr-set.sh (which handles the color profile).
out=DP-1
cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
if [ "$(swaymsg -t get_outputs | jq -r ".[] | select(.name==\"$out\") | .hdr")" = true ]; then
	"$cfg/sway/hdr-set.sh" off && notify-send -t 2000 "HDR off" "$out"
else
	"$cfg/sway/hdr-set.sh" on && notify-send -t 2000 "HDR on" "$out"
fi

#!/usr/bin/env sh
# Mod+F8 / quick settings: accurate (EDID primaries) <-> stretched (panel-native) on DP-1.
# No-op during HDR. State marker is written BEFORE the swaymsg call so the eww `displays`
# listener (re-run on sway's output event) reads the new state.
out=DP-1
state="${XDG_RUNTIME_DIR:-/tmp}/sway-stretch-$out"
if [ "$(swaymsg -t get_outputs | jq -r ".[] | select(.name==\"$out\") | .hdr")" = true ]; then
	notify-send -t 2000 "Color: HDR active" "toggle ignored on $out"
	exit 0
fi
if [ -f "$state" ]; then
	rm -f "$state"
	swaymsg "output $out color_profile --device-primaries gamma22"
	notify-send -t 2000 "Color: accurate" "$out"
else
	: >"$state"
	swaymsg "output $out color_profile gamma22"
	notify-send -t 2000 "Color: stretched" "$out"
fi

#!/usr/bin/env sh
# Single entry point for HDR on the QD-OLED (DP-1). Sway refuses `hdr on` while an output
# color profile is set, so the profile is dropped before HDR and restored after
# (accurate = EDID primaries, unless color-toggle.sh left it stretched).
# Callers: hdr-toggle.sh (Mod+F9), eww quicksettings, eww mode, eww reset-displays.
out=DP-1
stretch="${XDG_RUNTIME_DIR:-/tmp}/sway-stretch-$out"
hdr_now() { swaymsg -t get_outputs | jq -r ".[] | select(.name==\"$out\") | .hdr"; }

case "${1:-}" in
on)
	swaymsg "output $out color_profile gamma22"
	swaymsg "output $out hdr on"
	swaymsg "output $out render_bit_depth 10"
	;;
off)
	swaymsg "output $out hdr off"
	swaymsg "output $out render_bit_depth 10"
	if [ -f "$stretch" ]; then
		swaymsg "output $out color_profile gamma22"
	else
		swaymsg "output $out color_profile --device-primaries gamma22"
	fi
	;;
toggle)
	if [ "$(hdr_now)" = true ]; then "$0" off; else "$0" on; fi
	;;
*)
	echo "usage: $0 on|off|toggle" >&2
	exit 1
	;;
esac

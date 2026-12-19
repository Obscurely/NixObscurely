#!/usr/bin/env sh
# ~/.config/sway/init.sh --- exec_always hook.
# Runs on every sway start/reload. Safe no-op by default; Any kind of custom setup goes here

# GTK4/libadwaita apps (and GTK apps via the dconf backend) read theme/icon/
# cursor/font from gsettings, NOT gtk-3.0/settings.ini — so on a GNOME-less
# Wayland session they fall back to Adwaita/no icons. Push the theme here to
# match. (settings.ini still covers pure GTK2/3 apps.)
gsettings set org.gnome.desktop.interface gtk-theme 'Mont-Blanc-Dark' 2>/dev/null
gsettings set org.gnome.desktop.interface icon-theme 'Mont-Blanc-Dark' 2>/dev/null
gsettings set org.gnome.desktop.interface cursor-theme 'volantes_cursors' 2>/dev/null
gsettings set org.gnome.desktop.interface cursor-size 32 2>/dev/null
gsettings set org.gnome.desktop.interface font-name 'Fira Sans 17' 2>/dev/null
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null
# Tiling WM: drop client-side window controls (min/max/close) from GTK/libadwaita
# header bars — sway owns window management, so the CSD buttons are just clutter.
gsettings set org.gnome.desktop.wm.preferences button-layout ':' 2>/dev/null
# font config
gsettings set org.gnome.desktop.interface font-hinting 'none' 2>/dev/null
gsettings set org.gnome.desktop.interface font-antialiasing 'grayscale' 2>/dev/null

# eog: thumbnail column on the left, fixed width; wheel scrolls, ctrl+wheel zooms;
# status bar, side pane (EXIF), properties details, date in the status bar.
dconf write /org/gnome/eog/ui/image-gallery true
dconf write /org/gnome/eog/ui/image-gallery-position "'left'"
dconf write /org/gnome/eog/ui/image-gallery-resizable false
dconf write /org/gnome/eog/ui/statusbar true
dconf write /org/gnome/eog/ui/sidebar true
dconf write /org/gnome/eog/ui/propsdialog-show-details true
dconf write /org/gnome/eog/view/scroll-wheel-zoom false
dconf write /org/gnome/eog/plugins/active-plugins "['statusbar-date']"

# Lift the kernel's `video=HDMI-A-2:d` DRM force now that sway owns KMS (past the greeter),
# so the 1080p (HDMI-A-2) hotplugs normally and appears in the quick-settings panel as a
# toggleable (still-disabled) output. Boot/greeter stay protected by the force. Needs root
# (writes a DRM sysfs node) → scoped passwordless-sudo rule + helper live in hosts/main.
# `-n` never prompts; harmless no-op on hosts/sessions without the rule.
sudo -n /run/current-system/sw/bin/clear-hdmi-force 2>/dev/null || true

# Setup tmux sessions
tmux new-session -d -s main &
tmux new-session -d -s code &
tmux new-session -d -s dev &

exit 0

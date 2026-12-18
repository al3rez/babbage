#!/bin/sh
# Copies the XFCE desktop's settings from a live home folder into xfce/home, so the repo (and the
# ISO built from it) matches the desktop as it is now. Only the desktop's own files, listed below;
# never browser profiles, accounts or other apps' state.
#   xfce/capture.sh [home]      (default: $HOME)
set -eu
src=${1:-$HOME}
dst=$(cd "$(dirname "$0")" && pwd)/home
cd "$src"

files="
.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml
.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml
.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml
.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml
.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-keyboard-shortcuts.xml
.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-terminal.xml
.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-notifyd.xml
.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-clipman.xml
.config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml
.config/xfce4/terminal/terminalrc
.config/xfce4/helpers.rc
.config/xfce4/panel/launcher-25/spotlight.desktop
.config/xfce4/panel/launcher-26/control-center.desktop
.config/gtk-3.0/gtk.css
.config/gtk-3.0/settings.ini
.config/ghostty/config.ghostty
.config/ghostty/iterm-tabs.css
.config/autostart/plank.desktop
.config/autostart/force-titlebars.desktop
.config/autostart/follow-color-scheme.desktop
.config/autostart/com.onepassword.OnePassword.desktop
.config/autostart/xfce4-clipman-plugin-autostart.desktop
.config/autostart/nm-applet.desktop
.config/autostart/redraw-after-wake.desktop
.config/autostart/blueman.desktop
.config/systemd/user/menubar-popovers.service
.config/systemd/user/color-scheme-by-time.service
.config/systemd/user/color-scheme-by-time.timer
.config/systemd/user/xdg-desktop-portal-gtk.service.d/retry-until-display.conf
.local/bin/force-titlebars
.local/bin/follow-color-scheme
.local/bin/color-scheme-by-time
.local/bin/menubar-popovers
.local/bin/bar-icons
.local/bin/xfce4-clipman
.local/bin/xfce4-panel
.local/bin/clipman-autostart
.local/bin/1password-autostart
.local/bin/nordvpn-link
.local/bin/nordvpn-gui-launch
.local/bin/redraw-after-wake
.local/share/applications/nordvpn-gui.desktop
.local/share/applications/nordvpn-link.desktop
.local/share/applications/bar-icons.desktop
.local/share/applications/slack.desktop
.local/share/applications/com.t3tools.T3Code.desktop
.local/share/icons/cursor-cube-white.svg
.local/share/backgrounds/desktop-background-1.png
"
# whole folders: the menu bar helpers, icon themes and overrides, window and GTK themes, cursor,
# wallpaper, dock launchers
dirs="
.local/share/babbage-menubar
.local/share/icons/Tango-Mac

.config/plank/dock1/launchers
.themes/Chrome-Light
.themes/Chrome-Dark
.themes/WhiteSur-Light
.icons/WhiteSur-cursors
"
# app icons fitted to the dock's 87.5% (make-app-icon style), in every hicolor size
icons="google-chrome grok-bot slack chatgpt com.t3tools.T3Code com.mitchellh.ghostty nordvpn-gui"

for f in $files; do
  [ -e "$f" ] || { echo "missing: $f" >&2; continue; }
  install -D -m "$(stat -c %a "$f")" "$f" "$dst/$f"
done
for d in $dirs; do
  [ -d "$d" ] || { echo "missing: $d" >&2; continue; }
  rm -rf "${dst:?}/$d"; mkdir -p "$dst/$d"
  # no build output or caches: install.sh builds the shims, GTK rebuilds icon caches
  tar -C "$d" --exclude='*.so' --exclude=__pycache__ --exclude=icon-theme.cache -cf - . | tar -C "$dst/$d" -xf -
done
for i in $icons; do
  for p in .local/share/icons/hicolor/*/apps/$i.png .local/share/icons/hicolor/*/apps/$i.svg; do
    [ -f "$p" ] && [ ! -L "$p" ] && install -D -m 644 "$p" "$dst/$p"
  done
done

# machine-specific bits out
cd "$dst"
# Nix-profile Slack and Ghostty: the ISO installs Debian packages (/usr/bin/slack, Ghostty's .deb)
sed -i 's|^Exec=.*slack -s %U|Exec=/usr/bin/slack -s %U|' .local/share/applications/slack.desktop
sed -i 's|^Launcher=.*com.mitchellh.ghostty.desktop|Launcher=file:///usr/share/applications/com.mitchellh.ghostty.desktop|' \
  .config/plank/dock1/launchers/com.mitchellh.ghostty.dockitem
echo "captured into $dst"

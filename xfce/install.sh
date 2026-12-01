#!/bin/sh
# The XFCE desktop (the Grok Bot VM look) on a fresh Debian 13 machine, for one user.
#   sudo ./xfce/install.sh [user] [--autologin]
# Everything goes into that user's home folder, except the Debian packages, the Grok Bot
# title-bar patch (+ its apt hook) and, with --autologin, GDM's automatic login.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
user=xfce; autologin=
for a in "$@"; do case "$a" in --autologin) autologin=1 ;; *) user=$a ;; esac; done
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }

id "$user" >/dev/null 2>&1 || adduser --disabled-password --comment "$user" "$user"
home=$(getent passwd "$user" | cut -d: -f6)

# XFCE, the dock, Tango icons (the icon theme in use), the UI fonts, and what the scripts need
apt-get install -y xfce4 xfce4-goodies xfce4-screenshooter plank tango-icon-theme \
  fonts-inter fonts-cascadia-code fonts-jetbrains-mono fonts-adobe-sourcesans3 \
  python3-xlib python3-pil gnome-keyring libsecret-1-0

# the user's settings, themes, cursor, icons, wallpaper, dock, Chrome theme and scripts
cp -a "$here/home/." "$home/"
[ "$home" = /home/xfce ] || grep -rIl /home/xfce "$home/.config" "$home/.local/bin" 2>/dev/null |
  xargs -r sed -i "s|/home/xfce|$home|g"
# the same bash prompt as Babbage (files/bash/prompt.sh): dir, git branch, venv, exit code, duration, ❯
install -D -m 644 "$here/../files/bash/prompt.sh" "$home/.config/bash/prompt.sh"
grep -q 'config/bash/prompt.sh' "$home/.bashrc" 2>/dev/null ||
  printf '\n# custom prompt\n[ -f ~/.config/bash/prompt.sh ] && . ~/.config/bash/prompt.sh\n' >> "$home/.bashrc"
chown -R "$user:$user" "$home"
runuser -u "$user" -- fc-cache -f "$home/.local/share/fonts" >/dev/null 2>&1 || true

# Grok Bot: hide its own window buttons (the title bar has them), again after every update
install -m 755 "$here/system/grok-bot-titlebar" /usr/local/sbin/grok-bot-titlebar
install -m 644 "$here/system/99grok-bot-titlebar" /etc/apt/apt.conf.d/99grok-bot-titlebar
/usr/local/sbin/grok-bot-titlebar || true

if [ -n "$autologin" ]; then
  f=/etc/gdm3/daemon.conf
  sed -i -E '/^\s*#?\s*AutomaticLogin(Enable)?\s*=/d' "$f"
  sed -i "s/^\[daemon\]$/[daemon]\nAutomaticLoginEnable = true\nAutomaticLogin = $user/" "$f"
fi

cat <<EOF
Done for $user. Log in to the Xfce session. Left to do by hand (see xfce/README.md):
  - Chrome theme: chrome://extensions > Developer mode > Load unpacked >
    $home/.local/share/chrome-themes/minimal-white-tabs
  - TX-02 (Berkeley Mono) is a paid font: copy your own into $home/.local/share/fonts/TX-02
EOF

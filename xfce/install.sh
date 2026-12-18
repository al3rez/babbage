#!/bin/sh
# The XFCE desktop (Grok Bot VM look, Chrome-style title bars, Babbage's menu bar, Plank dock) on
# Debian 13. Run as root:
#   ./xfce/install.sh [user] [--autologin]   everything: system part, then that user's home
#   ./xfce/install.sh --system               the system part only: packages and apps (the ISO
#                                            build runs this inside the image, no systemd needed)
#   ./xfce/install.sh --user NAME            one user's home only, offline (the ISO installer runs
#                                            this for the account it creates)
# The rest (dconf, wallpaper on every monitor, icon sizes, user services) happens in the session
# at the first login: ~/.local/bin/xfce-firstlogin.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
repo=$(dirname "$here")
mode=all user=xfce autologin=
while [ $# -gt 0 ]; do
  case "$1" in
    --system) mode=system ;;
    --user) mode=user; user=$2; shift ;;
    --autologin) autologin=1 ;;
    *) user=$1 ;;
  esac
  shift
done
[ "$(id -u)" = 0 ] || { echo "run as root (sudo)"; exit 1; }
export DEBIAN_FRONTEND=noninteractive

system() {
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  # in an image build (no systemd running), packages must not try to start services
  if [ ! -d /run/systemd/system ] && [ ! -e /usr/sbin/policy-rc.d ]; then
    printf '#!/bin/sh\nexit 101\n' >/usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d
    trap 'rm -rf "$tmp" /usr/sbin/policy-rc.d' EXIT
  fi

  # third-party apt repos: Grok Bot (Cursor), Tailscale, 1Password, NordVPN; keys are in files/apt
  install -Dm644 "$repo/files/apt/grok-bot.gpg" /usr/share/keyrings/grok-bot.gpg
  printf 'Types: deb\nURIs: https://downloads.cursor.com/aptrepo\nSuites: grok-bot\nComponents: main\nSigned-By: /usr/share/keyrings/grok-bot.gpg\n' \
    >/etc/apt/sources.list.d/grok-bot.sources
  install -Dm644 "$repo/files/apt/tailscale.gpg" /usr/share/keyrings/tailscale-archive-keyring.gpg
  printf 'Types: deb\nURIs: https://pkgs.tailscale.com/stable/debian\nSuites: trixie\nComponents: main\nSigned-By: /usr/share/keyrings/tailscale-archive-keyring.gpg\n' \
    >/etc/apt/sources.list.d/tailscale.sources
  install -Dm644 "$repo/files/apt/1password.gpg" /usr/share/keyrings/1password-archive-keyring.gpg
  printf 'Types: deb\nURIs: https://downloads.1password.com/linux/debian/amd64\nSuites: stable\nComponents: main\nSigned-By: /usr/share/keyrings/1password-archive-keyring.gpg\n' \
    >/etc/apt/sources.list.d/1password.sources
  install -Dm644 "$repo/files/apt/1password.pol" /etc/debsig/policies/AC2D62742012EA22/1password.pol
  install -Dm644 "$repo/files/apt/1password.gpg" /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg
  install -Dm644 "$repo/files/apt/nordvpn.asc" /usr/share/keyrings/nordvpn.asc   # BC54 80EF EC5C 081C E5BC FBE2 6B21 9E53 5C96 4CA1
  printf 'Types: deb\nURIs: https://repo.nordvpn.com/deb/nordvpn/debian\nSuites: stable\nComponents: main\nSigned-By: /usr/share/keyrings/nordvpn.asc\n' \
    >/etc/apt/sources.list.d/nordvpn.sources
  apt-get update -q

  # Debian: XFCE and its plugins, the dock, Tango icons, the UI fonts, the tray/menu bar helpers'
  # Python and GTK bits, compilers for the two small GTK shims, Flatpak, Bluetooth, network applet
  apt-get install -y -q xfce4 xfce4-goodies xfce4-clipman xfce4-pulseaudio-plugin xfce4-appfinder \
    plank tango-icon-theme fonts-inter fonts-cascadia-code fonts-jetbrains-mono fonts-adobe-sourcesans3 \
    python3-xlib python3-gi python3-pil python3-cairo gir1.2-gtk-3.0 gir1.2-atspi-2.0 gir1.2-rsvg-2.0 \
    libgtk-3-bin dconf-cli x11-xserver-utils xclip xdotool libnotify-bin gcc libc6-dev \
    gnome-keyring libsecret-1-0 network-manager-gnome blueman flatpak curl ca-certificates \
    grok-bot tailscale 1password 1password-cli nordvpn nordvpn-gui

  # vendor .debs: Chrome and ChatGPT (each adds its own signed apt repo for updates), Slack,
  # Ghostty (community Debian build), T3 Code nightly (checked against the release's digest)
  curl -fL --retry 3 -o "$tmp/chrome.deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
  curl -fL --retry 3 -o "$tmp/chatgpt.deb" https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb
  url=$(curl -fsS 'https://slack.com/api/desktop.latestRelease?arch=x64&variant=deb' |
    python3 -c 'import json,sys; print(json.load(sys.stdin)["download_url"])')
  curl -fL --retry 3 -o "$tmp/slack.deb" "$url"
  for spec in "mkasberg/ghostty-ubuntu amd64_trixie.deb false ghostty" "pingdotgg/t3code -amd64.deb true t3code"; do
    set -- $spec
    asset=$(curl -fsSL "https://api.github.com/repos/$1/releases?per_page=10" | python3 -c '
import json, sys
suffix, pre = sys.argv[1], sys.argv[2] == "true"
r = next(r for r in json.load(sys.stdin) if r["prerelease"] == pre)
a = next(a for a in r["assets"] if a["name"].endswith(suffix))
print(a["browser_download_url"], a["digest"].split(":", 1)[1])' "$2" "$3")
    curl -fL --retry 3 -o "$tmp/$4.deb" "${asset% *}"
    echo "${asset#* }  $tmp/$4.deb" | sha256sum -c -
  done
  apt-get install -y -q "$tmp/chrome.deb" "$tmp/chatgpt.deb" "$tmp/slack.deb" "$tmp/ghostty.deb" "$tmp/t3code.deb"

  # Telegram from Flathub (Debian 13 has no package), system-wide
  flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  flatpak install --system -y --noninteractive flathub org.telegram.desktop

  # two small GTK shims, preloaded by wrappers in /usr/local/bin (ahead of /usr/bin on every
  # PATH, so whatever starts them gets the wrapper): Clipman without its own tray icon (the menu
  # bar's clipboard glyph opens it), the panel's start-menu icons at 24px instead of GTK's 16px
  install -d /usr/local/lib/xfce-desktop
  cc -shared -fPIC -O2 -o /usr/local/lib/xfce-desktop/clipman-no-tray.so "$repo/files/clipman/no-tray.c" -ldl
  cc -shared -fPIC -O2 -o /usr/local/lib/xfce-desktop/menu-icons.so "$here/system/menu-icons.c" -ldl
  for w in xfce4-clipman:clipman-no-tray xfce4-panel:menu-icons; do
    printf '#!/bin/sh\n# %s with /usr/local/lib/xfce-desktop/%s.so preloaded (xfce/install.sh)\nexport LD_PRELOAD=/usr/local/lib/xfce-desktop/%s.so${LD_PRELOAD:+:$LD_PRELOAD}\nexec /usr/bin/%s "$@"\n' \
      "${w%%:*}" "${w#*:}" "${w#*:}" "${w%%:*}" >"/usr/local/bin/${w%%:*}"
    chmod 755 "/usr/local/bin/${w%%:*}"
  done

  # Chrome: its own title bar (drawn like Chrome-Light/Dark) for new profiles
  install -d /opt/google/chrome
  printf '{"browser":{"custom_chrome_frame":true}}\n' >/opt/google/chrome/initial_preferences

  # Grok Bot: hide its own window buttons (the title bar has them), again after every update
  install -m 755 "$here/system/grok-bot-titlebar" /usr/local/sbin/grok-bot-titlebar
  install -m 644 "$here/system/99grok-bot-titlebar" /etc/apt/apt.conf.d/99grok-bot-titlebar
  /usr/local/sbin/grok-bot-titlebar || true

  # Tailscale's daemon at boot (works in a chroot too: only the symlink)
  systemctl enable tailscaled >/dev/null 2>&1 || true
}

user_home() {
  id "$user" >/dev/null 2>&1 || adduser --disabled-password --comment "$user" "$user"
  home=$(getent passwd "$user" | cut -d: -f6)

  # settings, themes, cursor, icons, wallpaper, dock, menu bar helpers, scripts, user services
  cp -a "$here/home/." "$home/"
  [ "$home" = /home/xfce ] || grep -rIl /home/xfce "$home/.config" "$home/.local/bin" \
    "$home/.local/share/applications" 2>/dev/null | xargs -r sed -i "s|/home/xfce|$home|g"
  # user services on from the first login (the links `systemctl --user enable` would make)
  u=$home/.config/systemd/user
  mkdir -p "$u/default.target.wants" "$u/timers.target.wants"
  ln -sf ../menubar-popovers.service "$u/default.target.wants/menubar-popovers.service"
  ln -sf ../color-scheme-by-time.timer "$u/timers.target.wants/color-scheme-by-time.timer"
  # what needs the session runs once at the first login
  printf '[Desktop Entry]\nType=Application\nName=Finish the desktop setup\nExec=%s/.local/bin/xfce-firstlogin\nNoDisplay=true\nX-GNOME-Autostart-enabled=true\n' \
    "$home" >"$home/.config/autostart/xfce-firstlogin.desktop"
  # default apps: Chrome for the web; Slack, NordVPN and T3 Code links to their apps
  printf '[Default Applications]\nx-scheme-handler/http=google-chrome.desktop\nx-scheme-handler/https=google-chrome.desktop\ntext/html=google-chrome.desktop\nx-scheme-handler/slack=slack.desktop\nx-scheme-handler/nordvpn=nordvpn-link.desktop\nx-scheme-handler/t3code=com.t3tools.T3Code.desktop\n' \
    >"$home/.config/mimeapps.list"
  # the same bash prompt as Babbage (files/bash/prompt.sh): dir, git branch, venv, exit code, duration, ❯
  install -D -m 644 "$repo/files/bash/prompt.sh" "$home/.config/bash/prompt.sh"
  grep -q 'config/bash/prompt.sh' "$home/.bashrc" 2>/dev/null ||
    printf '\n# custom prompt\n[ -f ~/.config/bash/prompt.sh ] && . ~/.config/bash/prompt.sh\n' >>"$home/.bashrc"
  # NordVPN's app and CLI need its group
  getent group nordvpn >/dev/null && usermod -aG nordvpn "$user"
  chown -R "$user:$user" "$home"
  runuser -u "$user" -- fc-cache -f "$home/.local/share/fonts" >/dev/null 2>&1 || true
}

case $mode in
  system) system ;;
  user) user_home ;;
  all) system; user_home ;;
esac

if [ -n "$autologin" ]; then
  if [ -f /etc/gdm3/daemon.conf ]; then
    f=/etc/gdm3/daemon.conf
    sed -i -E '/^\s*#?\s*AutomaticLogin(Enable)?\s*=/d' "$f"
    sed -i "s/^\[daemon\]$/[daemon]\nAutomaticLoginEnable = true\nAutomaticLogin = $user/" "$f"
  else
    mkdir -p /etc/lightdm/lightdm.conf.d
    printf '[Seat:*]\nautologin-user=%s\n' "$user" >/etc/lightdm/lightdm.conf.d/50-autologin.conf
  fi
fi
[ "$mode" = system ] || echo "Done for $user: log in to the Xfce session; the first login finishes the setup."

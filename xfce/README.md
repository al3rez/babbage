# XFCE desktop (the Grok Bot VM look)

The XFCE desktop this machine logs into: the Grok Bot VM's XFCE look (WhiteSur-Light, Plank dock),
Chrome-style title bars on every window (light and dark, following the time of day), Babbage's
menu bar at the top with the Cursor cube as its menu, and the apps it's used with. It lives in one
user's home folder plus a few system packages, separate from Babbage's Nix/i3 setup in the rest of
this repo. **The ISO installs it** (`iso/`); `install.sh` puts it on an existing Debian 13.

```sh
sudo ./xfce/install.sh alice              # packages and apps, then alice's home (created if missing)
sudo ./xfce/install.sh alice --autologin  # same, and log alice in automatically (GDM or LightDM)
xfce/capture.sh                           # copy a live home's desktop settings back into xfce/home
```

| Part | When | What |
|---|---|---|
| `install.sh --system` | ISO build (inside the image), or the first part of a plain run | apt repos (Grok Bot, Tailscale, 1Password, NordVPN; keys in `files/apt/`), the Debian packages, Chrome, ChatGPT, Slack, Ghostty (community Debian build), T3 Code nightly, Telegram (Flathub), Chrome's first-run prefs, the two GTK shims and their wrappers in `/usr/local/bin`, the Grok Bot title-bar patch and its apt hook |
| `install.sh --user NAME` | the ISO installer, for the account it creates (offline) | `home/` into the home folder (paths rewritten), user services enabled, default apps, the bash prompt, the `nordvpn` group |
| `xfce-firstlogin` | once, at the first login (autostart, removes itself) | dconf (dock items, interface keys), the wallpaper on every monitor whatever the outputs are called, icon caches, the menu bar's icon sizes, user services started; log in `~/.local/state/xfce-firstlogin.log` |

## What it looks like

| Part | Setting | Where |
|---|---|---|
| App theme | WhiteSur-Light (GTK 2/3/4) | `home/.themes/WhiteSur-Light`, `xsettings` `/Net/ThemeName` |
| Icons | `Tango-Mac`: Tango plus Babbage's macOS-proportioned menu bar glyphs (volume, search, Control Centre, Wi-Fi, Bluetooth, clipboard, Telegram) | `home/.local/share/icons/Tango-Mac`, `/Net/IconThemeName` |
| Cursor | WhiteSur-cursors, 24 px | `home/.icons/WhiteSur-cursors` |
| Fonts | Inter 11 for the UI; monospace TX-02 (not included, paid) | `/Gtk/FontName`, `/Gtk/MonospaceFontName` |
| Scale | 144 DPI (1.5×); text-scaling-factor 1.5 for apps that read it (NordVPN's Flutter app) | `/Xft/DPI`, `xfce-desktop/dconf.ini` |
| Wallpaper | `desktop-background-1.png` on every monitor and workspace, zoomed | `home/.local/share/backgrounds`, set by `xfce-firstlogin` |
| Dock | Plank at the bottom, always shown, 48 px: Thunar, Chrome, Slack, 1Password, Ghostty, Grok Bot, NordVPN, T3 Code, ChatGPT; every icon fitted to 87.5% of its square (Grok Bot's) | `home/.config/plank/dock1/launchers`, `dconf.ini`, `home/.local/share/icons/hicolor` |
| Start menu | the Cursor cube; its icons at 24 px instead of GTK's forced 16 px (`menu-icons.c`, preloaded into the panel by the `/usr/local/bin/xfce4-panel` wrapper) | `system/menu-icons.c` |
| Wheel on the desktop | scrolls, doesn't switch workspaces | `xfwm4` `/general/scroll_workspaces = false` |
| Ghostty | `window-decoration = server` (the Chrome title bar), `window-theme = system`, tabs like iTerm2's classic tab bar in light and dark | `home/.config/ghostty/` |
| Bash prompt | Babbage's: directory, git branch, venv, exit code, duration, `❯` | `../files/bash/prompt.sh` |

## Menu bar (Babbage's)

Transparent, 36 px, white glyphs: the Cursor cube on the left; on the right the tray, volume,
search (xfce4-appfinder), Control Centre (XFCE Settings) and the clock (`Sat Dec 5  7:49 PM`).

| Part | What | Where |
|---|---|---|
| Tray popovers | Babbage's `menubar-popovers`: every tray app as a flat white glyph with a macOS-style popover (Tailscale, 1Password, Wi-Fi, Bluetooth, Telegram, NordVPN, Steam, any other); runs on Debian's Python/GTK as a user service | `home/.local/share/babbage-menubar/menubar-popovers`, `home/.config/systemd/user/menubar-popovers.service` |
| Clipboard | Clipman, without its own colour tray icon (`files/clipman/no-tray.c` preloaded by `/usr/local/bin/xfce4-clipman`; its legacy icon is also hidden in the tray); the bar's clipboard glyph opens its history | `install.sh`, `xfce4-panel.xml` |
| Wi-Fi | nm-applet in indicator mode so the white glyph replaces it | `home/.config/autostart/nm-applet.desktop` |
| Icon sizes | every glyph at one optical size, the way macOS draws SF Symbols: a round glyph `tray-size` px across (16 pt circle per Apple's menu bar extras; 22 px here), glyphs measured by `glyph_size.py`; volume, search and Control Centre by the same rule (`bar-glyphs`), hand corrections in `icon-sizes.json`. `bar-icons` opens Babbage's sizer, `bar-icons apply` redraws | `home/.local/share/babbage-menubar/` |
| Colour tray icons hidden | 1Password, Steam, Slack, Bluetooth, Wi-Fi, Deskflow, the "EN" input icon | `xfce4-panel.xml` `plugin-6` |

## Title bars: Chrome-Light and Chrome-Dark

Every window's title bar is drawn like Chrome's own, so Chrome and the other windows match.

| | Chrome-Light | Chrome-Dark |
|---|---|---|
| Bar, focused / unfocused | `#E2E2E2` / `#F0F0F0` | `#1F2020` / `#2B2B2B` (measured from Chrome's dark frame) |
| Glyphs ✕ _ □ ⌄ | `#5f6368` | `#E8EAED`, `#737475` unfocused |
| Hover / pressed | 42 px circle `#D3D3D3` / `#C4C4C4` | `#313131` / `#3D3D3D` |
| Buttons, geometry | left (`CHMO|`), 48 px each, 60 px bar, 11 px rounded top corners, no shadow | same |

How the corners stay clean (xfwm4 4.20, `src/frame.c` `frameSetShape`): a window's outline is the
union of its pieces' fully opaque pixels, so the close button's images have the corner's curve cut
out.

**Light by day, dark by night**, like Babbage: `color-scheme-by-time` sets the system colour
scheme (light from 07:00, dark from 19:00; a user timer at those times and at login).
`follow-color-scheme` switches xfwm4 between Chrome-Light and Chrome-Dark when it changes; Chrome,
Ghostty and GTK4 apps follow it through the desktop portal.

## Apps

| App | What | Where |
|---|---|---|
| Frameless apps (Electron) | `force-titlebars` gives every normal window the window manager's title bar back | `home/.local/bin/force-titlebars` |
| Grok Bot | its own buttons hidden: one CSS rule patched into its `app.asar`, re-applied by an apt hook after updates | `system/` |
| Chrome | its own title bar for new profiles (`/opt/google/chrome/initial_preferences`); default browser | `install.sh` |
| Slack | `slack://` handler, `StartupWMClass=slack` so the dock matches its window; menu bar hidden with `"autoHideMenuBar": true` in Slack's `root-state.json` (by hand, Slack closed) | `home/.local/share/applications/slack.desktop` |
| NordVPN | `nordvpn://` sign-in links handled with the `nordvpn` group (`nordvpn-link`), the app started with it (`nordvpn-gui-launch`), 1.5× text | `home/.local/bin/`, `home/.local/share/applications/` |
| 1Password | started at login on the real screen only (`1password-autostart`) | `home/.config/autostart/` |

## Not in this repo

TX-02 / Input Mono (paid or not redistributable: copy your own into `~/.local/share/fonts`),
browser profiles and accounts, the display layout (hardware-specific; `files/xorg/` has this
machine's NVIDIA config) and session state.

## Credits and licences

- WhiteSur GTK theme and cursors: [vinceliuice/WhiteSur-gtk-theme](https://github.com/vinceliuice/WhiteSur-gtk-theme) (MIT), [vinceliuice/WhiteSur-cursors](https://github.com/vinceliuice/WhiteSur-cursors) (GPL-3.0).
- Ghostty's Debian package: [mkasberg/ghostty-ubuntu](https://github.com/mkasberg/ghostty-ubuntu) (community build, digest-checked).
- Public Sans (OFL); Inter, Cascadia, JetBrains Mono and Source Sans 3 come from Debian packages.
- The menu button icon is the Cursor cube from Cursor's brand assets, recoloured white.
- `desktop-background-1.png` came with the Grok Bot VM; its source and licence are unknown.

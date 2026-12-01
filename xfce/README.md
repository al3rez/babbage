# XFCE desktop (the Grok Bot VM look)

The XFCE desktop this machine logs into: the Grok Bot VM's XFCE look (WhiteSur-Light theme,
Plank dock, minimal top panel), with Chrome-style title bars on every window. It lives entirely
in one user's home folder (`xfce`), separate from Babbage (the Nix/i3 setup in the rest of this
repo). `home/` is a copy of that home folder's settings; `install.sh` puts it on another machine.

```sh
sudo ./xfce/install.sh            # for the user "xfce" (created if missing)
sudo ./xfce/install.sh alice --autologin
```

## What it looks like

| Part | Setting | Where |
|---|---|---|
| App theme | WhiteSur-Light (GTK 2/3/4): light, rounded menus and popovers | `home/.themes/WhiteSur-Light`, `xsettings` `/Net/ThemeName` |
| Icons | Tango (Debian's default for XFCE) | `tango-icon-theme` package, `/Net/IconThemeName` |
| Cursor | WhiteSur-cursors, 24 px | `home/.icons/WhiteSur-cursors`, `/Gtk/CursorThemeName`, `/Gtk/CursorThemeSize` |
| Fonts | Inter 11 for the UI, TX-02 (Berkeley Mono) 11 for monospace and the terminal | `/Gtk/FontName`, `/Gtk/MonospaceFontName`, `xfce4-terminal` `/font-name` |
| Scale | 144 DPI (1.5×, for the 4K LG) | `/Xft/DPI` |
| Wallpaper | `desktop-background-1.png` (1920×1280, from the VM) on every monitor and workspace, zoomed | `home/.local/share/backgrounds`, `xfce4-desktop` `.../last-image`, `image-style = 5` |
| Top panel | 28 px, full width, at the top: menu button, stretch, clock (`%a %b %d  %l:%M %p`) | `xfce4-panel` `panel-1`, plugins 1–5 |
| Menu button | the Cursor cube in white | `home/.local/share/icons/cursor-cube-white.svg`, `plugin-2/button-icon` |
| Panel text | white (date/time and labels) | `home/.config/gtk-3.0/gtk.css` |
| Dock | Plank at the bottom, 48 px icons, zoom 150%: Chrome, Thunar, Terminal, 1Password | `home/.config/plank/dock1` |
| Dock icon sizes | Chrome and Grok Bot padded to the same visible size as the others (~86% of the slot) | `home/.local/share/icons/hicolor/*/apps/{google-chrome,grok-bot}.png` |
| Ghostty | TX-02 at 10 (like al3rez's), and `window-decoration = server`: the window manager's Chrome-Light title bar instead of GTK's header bar (Ghostty itself isn't installed by `install.sh`). Tabs look like iTerm2's classic tab bar (`gtk-custom-css`): a `#BBBBBB` strip between two `#686767` rules, equal-width tabs split by full-height lines, the current tab in the title bar's grey and open into it with a rounded bottom, bold centred titles, close button only on hover, same look when unfocused | `home/.config/ghostty/config.ghostty`, `home/.config/ghostty/iterm-tabs.css` |
| Slack | al3rez's Slack (Nix) registered for this user (`~/.local/share/applications/slack.desktop`, handles `slack://`), Chrome as the default browser so sign-in works, and the menu bar hidden (`"autoHideMenuBar": true` in `~/.config/Slack/storage/root-state.json`, set with Slack closed; Alt shows it) | not copied: Slack's state file holds account data |
| Bash prompt | the same as al3rez's: directory, git branch, venv, exit code, duration, then `❯` on its own line | `../files/bash/prompt.sh` → `~/.config/bash/prompt.sh`, loaded from `~/.bashrc` |
| Terminal | xfce4-terminal: TX-02 11, black on white, block cursor, no scrollbar, 100×30 | `xfce4-terminal.xml`, `home/.config/xfce4/terminal/terminalrc` |

## Title bars: Chrome-Light

Every window's title bar is drawn like Chrome's own (its tab strip on this desktop), so Chrome and
the other windows look the same.

| | Value |
|---|---|
| Theme | `Chrome-Light` (made for this: `home/.themes/Chrome-Light/xfwm4`), `xfwm4` `/general/theme` |
| Buttons | close, minimize, maximize, then a ⌄ window menu, on the left: `button_layout = CHMO|` |
| Glyphs | cut from Chrome's own title bar: same ✕ _ □, size, stroke and colour `#5f6368` |
| Geometry | 48 px per button from the window's left edge, 60 px tall bar (Chrome's tab strip), 11 px rounded top corners |
| Colours | bar `#E2E2E2` focused, `#F0F0F0` unfocused (the Chrome theme's frame colours); title text centred, `Inter Bold 11` |
| Hover / pressed | a 42 px circle behind the glyph, like Chrome's (`#D3D3D3` / `#C4C4C4` on the bar), on all four buttons |
| Shadows | off (`show_frame_shadow = false`), like Chrome |

How the corners stay clean (xfwm4 4.20 source, `src/frame.c` `frameSetShape`, `src/mypixmap.c`):
the window's outline is the union of its pieces' outlines, and a piece's outline is its image's
fully opaque pixels (alpha 255). The close button sits 1 px in from the left edge
(`frameLeft + button_offset`) and covers the rounded corner, so its images have the same curve cut
out; otherwise the corner fills with the frame's dark background. Corner edges are crisp (in or
out) for the same reason.

## Apps without a title bar

| App | What | Where |
|---|---|---|
| Any frameless app (Electron apps like Grok Bot) | `force-titlebars` turns the window manager's title bar back on for every normal window that asks for none (`_MOTIF_WM_HINTS` decorations 0), also when the app turns it off again. Chrome, the panel, Plank and the desktop keep their own. Starts at login. | `home/.local/bin/force-titlebars`, `home/.config/autostart/force-titlebars.desktop` |
| Grok Bot's own buttons | On Linux it is always frameless (`main-core.cjs`: `frame: false`) and draws its own ✕ _ □. `grok-bot-titlebar` adds one CSS rule hiding them (`.sand-window-controls`) to `index.html` inside its `app.asar`, rewriting the archive with the new size, offsets and SHA-256 integrity. Keeps the original as `app.asar.orig-<version>`. An apt hook re-applies it after every Grok Bot update. | `system/grok-bot-titlebar` → `/usr/local/sbin/`, `system/99grok-bot-titlebar` → `/etc/apt/apt.conf.d/` |

## Chrome

| | Value |
|---|---|
| Theme | "macOS Light", an unpacked theme: light grey tab strip `#E2E2E2`, white active tab and toolbar, light grey address field. Load once: `chrome://extensions` → Developer mode → Load unpacked → `~/.local/share/chrome-themes/minimal-white-tabs` |
| Title bar | Chrome's own (Settings → Appearance: "Use system title bar and borders" off), buttons on the left from `/Gtk/DecorationLayout` |
| Startup | continue where you left off |

## By hand

- **TX-02 (Berkeley Mono)** is a paid font and isn't in this repo: copy your own `.ttf` files into
  `~/.local/share/fonts/TX-02`.
- **Chrome logins** move between users only with the profile *and* the key Chrome encrypts
  cookies with (`Chrome Safe Storage` in the login keyring), with Chrome closed.
- **GDM auto-login** (`--autologin`): `AutomaticLoginEnable = true`, `AutomaticLogin = <user>` in
  `/etc/gdm3/daemon.conf`. With auto-login the keyring can't be unlocked by a password, so give the
  login keyring an empty one.

## Not in this repo

The WhiteSur icon set (the VM had it; Tango is used instead), the VM's other wallpapers, the
display layout (`displays.xml`, the NVIDIA config in `files/xorg/` covers it) and session state.

## Credits and licences

- WhiteSur GTK theme and cursors: [vinceliuice/WhiteSur-gtk-theme](https://github.com/vinceliuice/WhiteSur-gtk-theme) (MIT), [vinceliuice/WhiteSur-cursors](https://github.com/vinceliuice/WhiteSur-cursors) (GPL-3.0).
- Public Sans (OFL); Inter, Cascadia, JetBrains Mono and Source Sans 3 come from Debian packages.
- The menu button icon is the Cursor cube from Cursor's brand assets, recoloured white.
- `desktop-background-1.png` came with the Grok Bot VM; its source and licence are unknown.

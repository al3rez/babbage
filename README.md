<p align="center">
  <img src="docs/identity/icon-512.png" width="168" alt="Babbage">
</p>

<h1 align="center">Babbage</h1>

<p align="center">
  <b>An opinionated Debian 13 desktop, built with Nix</b><br>
  XFCE + i3 tiling · flat menu bar · Ghostty · notifications that slide into the bar
</p>

<p align="center"><sub>The face of the project is Charles Babbage, after an 1860 photograph (public domain), printed as a halftone. Identity: <a href="docs/identity/IDENTITY.md"><code>docs/identity/IDENTITY.md</code></a>.</sub></p>

---

An opinionated Debian 13 setup: XFCE running i3 tiling, one flat menu bar, Ghostty, and
notifications that slide into the bar. One command takes a fresh Debian install there,
built with a Nix Home Manager flake.

![Babbage at 4K](docs/screenshot.png)

<sub>3840×2160, taken in a Debian 13 VM set up by `bootstrap.sh generic`: two Ghostty windows
tiled by i3 (the focused one bright, the other dimmed), every window with the `ring` edge (picom's GLX
backend, as on the NVIDIA profile; the Mesa profile's xrender draws no edges), a
notification in the middle of the bar. Below, the two top halves at 1:1 (no scaling).</sub>

| Left: workspace + pinned apps | Right: notification in the bar, status icons, clock |
|---|---|
| ![left half at 1:1](docs/zoom-left.png) | ![right half at 1:1](docs/zoom-right.png) |

The second monitor (ASUS MB16FC, 1920×1200 at 150%) gets its own bar: only its own workspaces
(4–6), the same pinned apps, volume, search, control centre and clock; the tray stays on the main
bar. Taken on this machine with T3 Code open (its project list and thread blurred):

![ASUS monitor with its own menu bar and T3 Code](docs/screenshot-asus.png)

Window edges come in three styles (`edge` in `modules/compositor.nix`), shown here 3× where the
focused window (left) meets an unfocused one:

| `ring` (default): 1pt dark outline + light rim | `hairline`: 1pt light rim, brightest on top | `gloss`: a glint lit from the top-left |
|---|---|---|
| ![ring edge](docs/edge-ring.png) | ![hairline edge](docs/edge-hairline.png) | ![gloss edge](docs/edge-gloss.png) |

Installed and pinned by default, each with a matching rounded icon (Telegram and Hex live in the tray):

| | | | | | |
|:-:|:-:|:-:|:-:|:-:|:-:|
| <a href="https://ghostty.org"><img src="docs/apps/ghostty.png" width="64" alt="Ghostty"></a><br><sub>Ghostty</sub> | <a href="https://cursor.com"><img src="docs/apps/grok-bot.png" width="64" alt="Grok Bot"></a><br><sub>Grok Bot</sub> | <a href="https://openai.com/chatgpt/desktop/"><img src="docs/apps/chatgpt.png" width="64" alt="ChatGPT"></a><br><sub>ChatGPT</sub> | <a href="https://github.com/pingdotgg/t3code"><img src="docs/apps/t3code.png" width="64" alt="T3 Code"></a><br><sub>T3 Code</sub> | <a href="https://slack.com"><img src="docs/apps/slack.png" width="64" alt="Slack"></a><br><sub>Slack</sub> | <a href="https://web.whatsapp.com"><img src="docs/apps/whatsapp.png" width="64" alt="WhatsApp"></a><br><sub>WhatsApp</sub> |
| <a href="https://chromewebstore.google.com/detail/line/ophjlpahpchlmihnnnihgmmeilfjmjjc"><img src="docs/apps/line.png" width="64" alt="LINE"></a><br><sub>LINE</sub> | <a href="https://music.apple.com"><img src="docs/apps/apple-music.png" width="64" alt="Apple Music"></a><br><sub>Apple Music</sub> | <a href="https://github.com/deepseek-ai/deepseek-harness"><img src="docs/apps/deepseek-harness.png" width="64" alt="DeepSeek Harness"></a><br><sub>DeepSeek Harness</sub> | <a href="https://www.google.com/chrome/"><img src="docs/apps/google-chrome.png" width="64" alt="Chrome"></a><br><sub>Chrome</sub> | <a href="https://store.steampowered.com"><img src="docs/apps/steam.png" width="64" alt="Steam"></a><br><sub>Steam</sub> | <a href="https://telegram.org"><img src="docs/apps/telegram.png" width="64" alt="Telegram"></a><br><sub>Telegram</sub> | <a href="https://anoma.ly/hex/"><img src="docs/apps/hex.png" width="64" alt="Hex"></a><br><sub>Hex</sub> |

Notifications are one line in the middle of the bar: no card, no background. picom slides them
down in and back up out (recorded in the VM at 60 fps, real speed, then 4× slower):

![notification sliding into the menu bar](docs/notification.gif)

Install from the ISO (UEFI, Secure Boot off; see [The ISO](#the-iso)), or on a Debian 13 you
already have, as any user:

```sh
git clone https://github.com/al3rez/babbage ~/.config/home-manager
~/.config/home-manager/bootstrap.sh generic    # any machine (Mesa)
~/.config/home-manager/bootstrap.sh            # the al3rez desk: NVIDIA, LG 4K + ASUS layout, Bangkok
```

After the first run, apply changes with (`--impure`: the profile takes your username from `$USER`):

```sh
home-manager switch --impure --flake ~/.config/home-manager#generic   # or #al3rez
```

## What it sets up

| Area | Where |
|---|---|
| i3 instead of xfwm4 in the XFCE session, 12px gaps, no window borders (picom dims unfocused windows instead) | `modules/session.nix`, `modules/i3.nix`, `files/i3/config` |
| Top bar: i3 workspace numbers, Ghostty + Grok Bot + ChatGPT + T3 Code + Slack + WhatsApp + LINE + Apple Music + DeepSeek Harness + Chrome + Steam left, tray / volume / search / control centre / clock right, ends aligned to i3 gaps. Two looks, `barStyle` in `modules/panel.nix`: `clear` (transparent over the wallpaper, the default) or `black` (flat solid black). NVIDIA profile: one bar per monitor, each listing only its own workspaces (tray on the LG only) | `modules/panel.nix`, `files/gtk-3.0/gtk.css` |
| Workspaces belong to a monitor: 1–3 the LG, 4–6 the ASUS (`Super+N` jumps to that monitor; `Super+Ctrl+←/→` sends a window across). Each bar always shows its own three numbers, read from i3's config by `i3-ws-bar` (focused bright, other monitor's dimmer, rest dim, empty faint, urgent red; click to switch) | `files/i3/config`, `modules/i3.nix`, `files/bin/i3-ws-bar` |
| Pinned apps behave like the macOS Dock: a click focuses the app's window wherever it is (any workspace or monitor) and starts it if it has none; a double-click opens a new window. A notification from a pinned app puts a small white dot under its icon on every bar until you focus it | `files/bin/focus-or-launch`, `modules/panel.nix`, `files/bin/menubar-popovers`, `modules/notifications.nix` |
| Grok Bot (Cursor's apt repo), ChatGPT with Codex (OpenAI's official .deb, which adds its signed apt repo for updates) and T3 Code nightly (GitHub, digest-checked), installed in the background; pinned on the bar with matching macOS squircle icons (`files/bin/make-app-icon` fits any app's artwork into Grok Bot's squircle) | `files/bin/install-desktop-apps`, `files/icons/hicolor/`, `modules/panel.nix` |
| Slack from nixpkgs (GPU-wrapped like Ghostty/Telegram), pinned with the same squircle icon (`slack-mac`, made with `make-app-icon`); its colour tray icon is hidden. The switch rebuilds a stale `~/.local/share/icons/hicolor` icon cache so newly added icons show up | `home.nix`, `modules/packages.nix`, `modules/panel.nix`, `modules/theme.nix`, `files/icons/hicolor/` |
| WhatsApp as a web app, the way Omarchy does it: WhatsApp Web in a Chromium (nixpkgs) app window with its own window class, pinned with the macOS WhatsApp icon (Mac App Store artwork through `make-app-icon --square`) | `modules/panel.nix`, `home.nix`, `files/icons/hicolor/` |
| LINE, which has no Linux app or web version: its official Chrome extension in a Chromium app window with its own profile and window class, pinned after WhatsApp with LINE's Mac App Store icon (`make-app-icon`). Chromium installs the extension from the Chrome Web Store into that profile by itself; on the first launch the window says "Installing LINE…" for a few seconds, then shows LINE's sign-in (email or QR code) | `modules/line.nix`, `modules/panel.nix`, `files/icons/hicolor/` |
| Apple Music as a web app: the web player (`music.apple.com/th/new`) in a Google Chrome app window with its own profile and window class, pinned after LINE with the new Apple Music icon (App Store artwork, `make-app-icon --square`). Chrome, not Chromium: playback needs Widevine DRM, which only Chrome ships | `modules/panel.nix`, `files/i3/config`, `files/icons/hicolor/` |
| DeepSeek Harness ([deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness), developer preview, MIT), pinned after WhatsApp with DeepSeek's App Store icon (`make-app-icon --square`). `dsh` runs the pinned npm release `0.2.2-rc.5` through `npx` on nodejs.org's official Node 24.21.0 (hash-pinned, used unpatched: the harness's native loader rejects nixpkgs' Node build). The pin starts the `dsh-web` user service (`dsh web` on 127.0.0.1:3080) if needed, reads the per-start access-token URL it printed, and opens it in a Chromium app window with its own profile and `DeepSeek` window class. Models come from an Alibaba Cloud Model Studio Token Plan: provider `bailian-tpp` (Alibaba's documented setup, DeepSeek V4.1 Flash as the default for new sessions, like omp; the first-run "Get started" sign-in popup is off via `ui-settings-models.credentialOnboarding: false`) in `~/.dsh/profiles/web/cordis.patch.yml`, which the Settings page also edits so it isn't managed here; the key is `BAILIAN_API_KEY` in `~/.config/dsh/bailian.env` (0600, not in the repo; the same Token Plan key omp uses as `alibaba-token-plan`), loaded by the service. The main window tiles (i3 rule; Chromium app windows have the pop-up role); DeepSeek's account sign-in popup still floats. It runs model-generated commands with your user's access, so keep it to project directories The Alibaba Cloud Model Studio model list keeps itself current: the `dsh-models-sync` user timer (2 minutes after login, then daily) reads the Token Plan Personal Edition list from Alibaba's own DeepSeek Harness guide (never the API: the plan's terms allow the key only for interactive use in coding/agent tools, and scripted calls can get it banned) and rewrites the provider's list in `~/.dsh/profiles/web/cordis.patch.yml` (chat models only, newest first per family, each model's own settings kept), then restarts `dsh-web` unless a session was written in the last 10 minutes. Run it by hand with `systemctl --user start dsh-models-sync`. New sessions default to `qwen4-max`, with the prompt caching and 262,144-token output limit Alibaba's guide gives for it, and image input: in a multi-step tool-calling test it made every required change and avoided every trap, ahead of DeepSeek V4 Pro (missed a file) and with fewer calls than V4.1 Flash. The default lives in `~/.dsh/profiles/web/cordis.patch.yml` (`agent-default-model`), not in this repo. The harness itself is a pinned npm version: bump `version` in `files/pkgs/dsh.nix` (`npm view @deepseek-ai/dsh dist-tags` shows the latest) | `files/pkgs/dsh.nix`, `modules/deepseek-harness.nix`, `modules/panel.nix`, `files/icons/hicolor/` |
| [Hex](https://anoma.ly/hex/) local voice dictation: hold Alt+Space, speak, release, and the text is pasted where the cursor is (Ctrl+Alt+V pastes the last one again); transcription runs on this machine. From Hex's official flake (`github:anomalyco/hex`, built from source, nixpkgs follows ours) with its Home Manager module, GPU-wrapped for Vulkan like the other apps. XFCE never starts `graphical-session.target`, so i3 starts `hex.service`; `hex-model` downloads the speech model once. Its tray icon is a white glyph of Hex's hexagon mark drawn by `menubar-popovers` (Hex itself sends a fixed colour bitmap). Update with `nix flake update hex`; `hex` opens its window | `modules/hex.nix`, `flake.nix`, `home.nix`, `files/i3/config` |
| Google Chrome from Google's `.deb` (its apt repo keeps it updated), pinned before Steam; Firefox is no longer installed by bootstrap or pinned. Chrome's icon uses `app.icns` from [Google's stable macOS download](https://dl.google.com/chrome/mac/universal/stable/GGRO/googlechrome.dmg), version 156.0.8078.80, fitted with the same `files/bin/make-app-icon` helper as the other apps and installed as a WhiteSur-Mac override. Chrome handles web links and is XFCE's preferred browser and Debian's `x-www-browser`. The user-local Slack entry handles `slack://` links from host browsers | `modules/packages.nix`, `files/bin/install-desktop-apps`, `modules/panel.nix`, `files/icons/WhiteSur-Mac/scalable/google-chrome.png` |
| Steam installed per-user from Flathub on activation, with Flatpak supplied by Nix and its session D-Bus services registered for Debian. Includes matching 64/32-bit NVIDIA runtimes without changing the host driver. Pinned after Chrome on both bars with official artwork from the installed Steam app, processed by `make-app-icon`, and click-to-focus behavior; also available as `steam`. Steam updates its client; update the Flatpak app/runtimes with `flatpak update --user` after switching Home Manager | `modules/packages.nix`, `modules/panel.nix`, `files/icons/WhiteSur-Mac/scalable/steam.png` |
| App launcher on `Super+d` (and the bar's search icon): xfce4-appfinder | `files/i3/config`, `modules/panel.nix` |
| Clipboard history on `Super+Shift+V`: XFCE's clipboard manager, xfce4-clipman (its searchable history window, floating). The bar's clipboard glyph opens its menu; that glyph is `menubar-popovers`' (so Bar Icon Sizes can resize it), and Clipman's own tray icon never docks: an `xfce4-clipman` wrapper ahead of `/usr/bin` on the session's PATH preloads `files/clipman/no-tray.c`, which keeps its GtkStatusIcon invisible (Clipman has no setting for it, and the tray can't hide it by name because Clipman titles it only after it docks) | `files/i3/config`, `modules/clipman.nix`, `files/clipman/no-tray.c` |
| Tray icons match in size automatically: each is drawn at the optical size of a round glyph `tray-size` px across (23 by default, in `files/panel/icon-sizes.json`). A glyph's optical size is the square root of its silhouette's area (the convex hull of what's drawn: a ring counts as a disc, the 3×3 Tailscale dots as a square, the Wi-Fi fan as its wedge), nudged smaller for solid shapes, which look heavier; nothing is hand-tuned, and any app that shows up in the tray later is sized by the same rule. `bar-icons apply` does this for Babbage's glyphs and the theme's (Clipboard, 1Password, Hex, Wi-Fi, Telegram, Tailscale), `menubar-popovers` for every other app's icon | `files/lib/glyph_size.py`, `files/bin/bar-icons`, `files/bin/menubar-popovers` |
| Bar Icon Sizes (`bar-icons`, or "Bar Icon Sizes" in the app finder): your bar as it is on screen, 3×, the pinned apps and the tray at their real places (read over AT-SPI), with rulers in real pixels: screen columns along the top, px from the bar's top down the side. "Tray icons" sets `tray-size`, and every tray icon follows; any pinned app or tray glyph (Clipboard, 1Password, Hex, Wi-Fi, Telegram, Tailscale; tray icons are found by shape) can also be sized by hand: click one, then drag its edges or corners, or ↑/↓ (height) and Shift+↑/↓ (width), proportions kept unless unticked; Reset puts it back (automatic for a tray icon, the artwork's own for a pinned app). Dashed guides mark its default size's top and bottom and stay put while you resize; the real bar follows as you go. Save writes the sizes to `files/panel/icon-sizes.json` (commit it); `bar-icons apply` draws them after every switch: pinned apps as PNGs drawn at that size, tray glyphs (Babbage's own, or the icon theme's) as scaled SVGs that `menubar-popovers` swaps in. With a fullscreen window over the bar (i3 hides it), it says so instead | `files/bin/bar-icons`, `files/panel/icon-sizes.json`, `modules/panel.nix`, `files/bin/menubar-popovers` |
| Region screenshot on `Ctrl+Shift+4` (like macOS ⌘⇧4): drag a region; it's saved to `~/Pictures/Screenshots/Screenshot <date> at <time>.png` and copied to the clipboard. Esc cancels | `modules/i3.nix`, `files/i3/config` |
| Light by day, dark by night: from 07:00 Adwaita and GNOME's `prefer-light` colour scheme, from 19:00 Adwaita-dark and `prefer-dark` (GTK3 apps take the theme; GTK4, Chrome, Electron and Ghostty follow the colour scheme). A user timer switches at those times and once at login; change them at the top of `modules/appearance.nix`. 144 DPI, Inter, WhiteSur-Mac icons, dark cursor (`mate-black`, 32 px, the same in every toolkit) | `modules/appearance.nix`, `modules/xfce.nix`, `modules/session.nix`, `modules/theme.nix` |
| picom: square window corners by default (`corners` in `modules/compositor.nix`: `square`, or `rounded` for 15px corners, 10pt at 1.5x) and a window edge style that follows either shape on app windows, chosen by `edge` in `modules/compositor.nix` (GLX only): `gloss`, a glass glint lit from the top-left (`gloss.frag`); `ring`, the macOS background-window edge, a 1pt dark outline plus a 1pt light inner rim (`edge-ring.frag`); `hairline`, the macOS key-window edge, a 1pt light rim brightest on top, darkening slightly on light windows (`edge-hairline.frag`). Every unfocused window dimmed, transparent bar, notification slide; frosted glass (blur) only behind menus and the tray popovers. Menus (tray right-click, panel, apps) styled like macOS light menus: frosted, rounded, dark text, blue highlight. Tray shows only white glyphs: Electron apps' colour tray icons (ChatGPT, Slack) are hidden | `modules/compositor.nix`, `files/picom/picom.conf`, `files/picom/*.frag`, `files/gtk-3.0/gtk.css`, `modules/panel.nix` |
| dunst: one line in the centre of the bar, text only (no app icon), slides in/out | `modules/notifications.nix`, `files/dunst/dunstrc` |
| Ghostty: Berkeley Mono (TX-02), size 10, terminal padding, Superlogical tabs, terminfo, omp's light theme by day and its dark theme by night (`themes/omp-light`, `themes/omp-dark`), and a curved-screen shader (`shaders/curve.glsl`: a slight CRT-style bulge and soft corner darkening, text stays sharp; remove `custom-shader` to turn it off). Panel icon: original rounded silver-frame [macOS artwork from Ghostty's repository](https://github.com/ghostty-org/ghostty/blob/main/macos/Assets.xcassets/AppIconImage.imageset/macOS-AppIcon-1024px.png), preserving the frame and matching Grok's visible bounds on a 512×512 canvas. Ghostty, Grok, and Steam have the same 26px visible height at the panel's 30px icon size (alpha ≥128); no extra squircle mask on Ghostty | `modules/ghostty.nix`, `files/ghostty/`, `files/icons/WhiteSur-Mac/scalable/com.mitchellh.ghostty.png` |
| Telegram Desktop with tray icon sized to match | `modules/packages.nix`, `files/icons/WhiteSur-Mac/` |
| Wallpaper (wallhaven gp7mq3, hash-pinned) | `home.nix` |
| Bash prompt | `modules/shell.nix`, `files/bash/prompt.sh` |
| Tailscale (official apt repo, daemon enabled, user is operator, Tailscale SSH on; run `tailscale up` once per machine). In the tray as a flat white dot mark like the other tray icons (faint when disconnected); clicking it opens a macOS-style popover (Wi-Fi, Telegram and Bluetooth open the same popover with their own menus): on/off switch, this device and its IP, every device with its IP (click copies), offline devices, exit node, admin console. The popovers also draw the bar's Wi-Fi, Bluetooth, Telegram and Tailscale icons, so they run as the `menubar-popovers` user service, which restarts itself if it ever exits. Any other app that puts an icon in the tray (Sunshine, say) gets the same: a stand-in drawn flat white (its symbolic icon if the theme has one, else its own icon's shape in white; an icon on an opaque tile keeps its bright parts) with its menu in the popover, and its own icon is added to the tray's hidden-items (again after a switch rewrites them); Slack and Chrome stay hidden with none. No microphone indicator: the volume item's own (red, on whenever anything records) is hidden. Tray order is pinned in `known-items`. Clipman's tray icon is [Lucide](https://lucide.dev)'s clipboard (ISC licence) in white, with the other tray icons' ~2.4px line weight, 20px tall (2px taller than the 18px glyphs, so the narrow board doesn't read small) (`clipman.svg`) | `bootstrap.sh`, `files/apt/tailscale.gpg`, `files/bin/menubar-popovers`, `files/icons/tailscale/`, `modules/panel.nix` |
| 1Password, native: the desktop app and the `op` CLI from 1Password's own apt repo (key and debsig policy checked against the published fingerprint), so it updates with apt. It starts hidden at login, so the Chrome extension, `op` and Quick Access work right away; Ctrl+Shift+Space opens Quick Access, floating. In the tray as a white glyph of its mark like the other tray icons (its own full-colour icon is hidden); clicking it opens a popover with Open 1Password, Quick Access and Lock. Turn on the SSH agent and CLI integration in its Developer settings | `bootstrap.sh`, `files/apt/1password.*`, `modules/panel.nix`, `files/bin/menubar-popovers`, `files/icons/tailscale/menubar-1password.svg`, `files/i3/config` |
| Rex server for the Macs ([Rex on Linux](https://www.superlogical.com/rex/docs/linux/installation), preview channel): Rex's own apt repo, pinned above Debian's unrelated Perl `rex`, and a personal server for the `xfce` account, the 24/7 desktop user (what `rex server install` does: `rex.socket`, linger on), so it starts at boot and runs while logged out. Rex for Mac adds it as a remote host, `ssh://xfce@al3rez-1`. Over Tailscale SSH that needs the tailnet's SSH rule set to `accept` for your own devices: the default `check` stops every new connection for a browser sign-in | `bootstrap.sh` |
| Power: monitors off after 10 idle minutes via XFCE DPMS; `display-blanking` disables the separate X screensaver timer. System never sleeps (`caffeine` user service holds a logind sleep block). On this machine, a 24/7 server for the Macs, `bootstrap.sh` also masks every sleep target, so not even GDM's login screen (which suspends after 20 idle minutes) can take it offline after a reboot | `modules/power.nix` |
| LG 4K@240 + ASUS MB16FC at native 1920x1200@75, dual-only `MetaModes` in `/etc/X11/xorg.conf.d/20-nvidia-desk.conf`, soft DPMS (`HardDPMS false`), and both outputs pinned as connected with their own EDIDs (`ConnectedMonitor` + `CustomEDID`, files in `files/xorg/edid/` with the monitors' serial numbers zeroed, installed to `/etc/X11/edid/`), so switching a monitor off with its power button no longer removes it from X: the layout, workspaces and menu bars stay put. XFCE's default profile matches this layout; automatic profile selection and hotplug dialogs are disabled. `apply-desk-layout` uses cached `xrandr --current` and does nothing when geometry/primary are already correct. `monitor-layout-guard` handles RandR changes and checks cached X DPMS/idle state every 5 seconds for user return without a RandR event. When the LG wakes from DPMS off it sometimes keeps dropping and retrying its DisplayPort link and stays black while X thinks it's on; the guard spots that in the X log (one monitor reconnecting 3+ times within 90 seconds, a good wake reconnects once), waits 25 seconds for the retries to stop, and gives that monitor one fresh mode set (another refresh rate, then back), which brings the picture back. Missing outputs retry with 10–300 second backoff; no modeset while asleep, idle, or an output is missing. Failed commands remain visible and a 30-second timeout kills the recovery process group. On the same 5-second tick it puts a menu bar back on its own monitor if i3 docked it on the other one (after a panel restart), going by the bar's own reserved-space property. Every monitor that is on must have a bar docked by i3: if one hasn't for 8 seconds while you're active (i3 dropped the bars after the monitors came back, or the panel is down or hung), it restarts xfce4-panel, killing it if it won't quit, at most once a minute. This also runs while the other monitor is off; a bar hidden under a fullscreen window counts as present and is left alone. It never probes the driver. Correct cached geometry cannot prove a panel physically woke up. Logs: `journalctl --user -u monitor-layout-guard` | `files/xorg/20-nvidia-desk.conf`, `files/xorg/edid/`, `files/bin/apply-desk-layout`, `files/bin/monitor-layout-guard`, `modules/monitors.nix` |
| Kernel updates never boot to a black screen: `linux-headers-amd64` is installed, so every new kernel brings its headers and DKMS builds the NVIDIA driver for it. After every apt run, `nvidia-kernel-check` (a `DPkg::Post-Invoke` hook) checks the newest kernel: if its driver is missing it builds it, or installs the missing headers in the background (`journalctl -u nvidia-kernel-headers`) so DKMS builds it. Until it's built, GRUB boots the newest kernel that has the driver (`GRUB_DEFAULT=saved` in `/etc/default/grub.d/nvidia-safe-kernel.cfg`, the hook sets the entry) and switches to the new one by itself once it's ready. If a kernel boots without the driver anyway (picked by hand, or the build failed), `nvidia-kernel-autofix.service` repairs it at boot: it waits for the network, installs that kernel's headers, builds and loads the driver and restarts the login screen, with no reboot, retrying every 30 seconds until it works. On a normal boot it exits at once `home-manager switch` warns when the headers or any of these files are missing | `files/bin/nvidia-kernel-check`, `files/apt/99nvidia-kernel-check`, `files/grub/nvidia-safe-kernel.cfg`, `files/systemd/nvidia-kernel-autofix.service`, `bootstrap.sh`, `modules/monitors.nix` |
| RGB lighting off: both DDR5 sticks (ENE) and the ASRock B850M board's lighting controller (RGB header and the three addressable headers), set to Off by OpenRGB on every login (`rgb-off` user service), since RAM lighting resets when power is cut. Needs OpenRGB's udev rules in `/etc/udev/rules.d` (`bootstrap.sh` installs them). The Logitech G304 is left alone | `modules/rgb.nix`, `bootstrap.sh` |

## The plain XFCE desktop

`xfce/` is a separate, non-Nix desktop and what the ISO installs: the Grok Bot VM's XFCE look
(WhiteSur-Light, Plank dock), Chrome-style title bars on every window (light by day, dark by
night), Babbage's menu bar with the Cursor cube as its menu, and the apps (Chrome, Ghostty, Slack,
Grok Bot, ChatGPT, T3 Code, 1Password, NordVPN, Tailscale, Telegram). Every setting is listed in
[xfce/README.md](xfce/README.md); `sudo ./xfce/install.sh <user>` sets it up on an existing Debian 13.

## The ISO

Babbage's installer works like [Omarchy's](https://github.com/omacom-io/omarchy-iso). It boots
into a few questions (keyboard, name, username, password, computer name, timezone, disk, and
whether to encrypt it; encryption is on by default and uses the same password), then writes a
prebuilt Debian 13 + Xfce system to the disk. No network is needed to install. The image already
has the XFCE desktop and its apps (`xfce/install.sh --system`, run while building); the installer
sets up the new account's home, and the first login finishes it (wallpaper on every monitor, dock,
menu bar). `babbage-setup` (Nix + i3) is still there to run by hand. UEFI only; turn Secure Boot off.

| Piece | Where |
|---|---|
| Build on Debian 13 as root: mmdebstrap builds the installed system (`iso/packages` + this repo, cloned to `/usr/share/babbage/repo`) as `rootfs.tar.zst`, live-build wraps it in a small live system | `iso/build` |
| Build without root: the same thing inside Debian's cloud image in QEMU/KVM (`KEEP=1` keeps the builder VM for the next run) | `iso/build-in-vm` |
| The installer: questions with gum, GPT (ESP, `/boot`, root), LUKS2, unpack, user, GRUB. A volume labelled `BABBAGECFG` with an `install.conf` makes it unattended | `iso/live/config/includes.chroot/usr/local/bin/babbage-install` |
| The XFCE desktop: image part, the new user's home, first login | `xfce/install.sh --system`, `--user`, `xfce/home/.local/bin/xfce-firstlogin` |
| The Nix/i3 edition, by hand after installing | `iso/target/usr/local/bin/babbage-setup` |
| Boot menu splash in the identity's colours | `iso/mksplash.py` |
| End-to-end test in QEMU (UEFI, no root): unattended encrypted install, unlock, boot, checks over serial, login-screen screenshot; `--full` also logs in, waits for the first-login setup and checks the desktop | `iso/test` |

```sh
iso/build-in-vm   # -> iso/out/babbage-<date>-amd64.iso (+ .sha256)
iso/test          # screenshots and serial logs in iso/out/test/
```

The landing page is `site/index.html` (static, no build step).

## Moving this machine onto the flake

The live desktop was set up by hand first; a few of those pieces would shadow or duplicate the Nix ones, so remove them before the first switch:

```sh
rm -f ~/.local/bin/ghostty ~/.local/bin/telegram                  # AppImage / tarball launchers
rm -f ~/.local/bin/i3-ws-bar                                      # now a Nix store script
rm -f ~/.local/share/applications/com.mitchellh.ghostty.desktop
rm -f ~/.config/autostart/picom.desktop                           # i3 starts picom now
rm -rf ~/.local/share/fonts/NerdFontsSymbolsOnly ~/.local/share/fonts/Inter  # Nix ships both
./bootstrap.sh
```

Home Manager moves any other existing file it takes over to `*.backup`.

Not in the repo: Berkeley Mono is a paid font, so `font-family = TX-02` only works once its
files are in `~/.local/share/fonts/BerkeleyMono-TX-02/`; without them Ghostty uses its default font.

The genmon slot files (`~/.config/xfce4/panel/genmon-*.rc`) are copied, not linked: the panel
writes plugin settings back on exit, so the switch stops the panel, replaces them, and starts it
again. Editing them by hand needs the same order (`xfce4-panel -q`, edit, `xfce4-panel &`).

## Tested

Fresh Debian 13 (trixie) VM, `task-xfce-desktop`, then `./bootstrap.sh generic`: i3 session,
transparent bar, wallpaper, Ghostty tabs + prompt, Telegram tray icon, centred notification, picom
all come up on first login.

## If the screen ever stays black

Nothing should cause this any more, but to recover without powering off:

- `Ctrl+Alt+F3`, log in, then `sudo systemctl restart gdm` (restarts the graphical session)
- or from another machine: `ssh al3rez@al3rez-1` over Tailscale (its tailnet name; a stale `al3rez` node holds the plain name), same command
- if a new X config is the cause: `sudo rm /etc/X11/xorg.conf.d/20-nvidia-desk.conf` first
- if it's black right after a kernel update, give it a few minutes: `nvidia-kernel-autofix` builds the driver and brings the login screen back (`journalctl -u nvidia-kernel-autofix`). By hand: `sudo apt install linux-headers-amd64 linux-headers-$(uname -r)`, then reboot. Or pick the previous kernel under GRUB's "Advanced options"

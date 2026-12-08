<div align="center">

# RADIUS TECH // RD-OS

**A cyberpunk desktop theme for KDE Plasma 6**

Black, neon yellow, coral red and cyan, sharp corners everywhere, and a wallpaper that shows live system data.<br>
Inspired by the in-game computer terminals of *Cyberpunk 2077*.

<sub>Built with the help of an AI assistant (Claude by Anthropic). Design direction, testing on real hardware and final decisions by Baris Aydin.</sub>

[![Release](https://img.shields.io/github/v/release/brs-aydin/radius-tech-cyberpunk-theme?color=fcee0a&labelColor=08080c&style=flat-square)](https://github.com/brs-aydin/radius-tech-cyberpunk-theme/releases)
[![KDE Plasma 6](https://img.shields.io/badge/KDE_Plasma-6-5ef6ff?logo=kde&logoColor=5ef6ff&labelColor=08080c&style=flat-square)](https://kde.org/plasma-desktop/)
[![lint](https://img.shields.io/github/actions/workflow/status/brs-aydin/radius-tech-cyberpunk-theme/lint.yml?label=lint&labelColor=08080c&color=1ef0a0&style=flat-square)](https://github.com/brs-aydin/radius-tech-cyberpunk-theme/actions/workflows/lint.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-ff6056?labelColor=08080c&style=flat-square)](LICENSE)
[![Stars](https://img.shields.io/github/stars/brs-aydin/radius-tech-cyberpunk-theme?color=fcee0a&labelColor=08080c&style=flat-square)](https://github.com/brs-aydin/radius-tech-cyberpunk-theme/stargazers)

![Live HUD wallpaper](screenshots/hud.gif)

<sub>The wallpaper is live: every number, graph and log line above is real system data.</sub>

![Full setup with themed windows](screenshots/rice.png)

</div>

---

## Contents

- [Overview](#overview)
- [Screenshots](#screenshots)
- [Requirements](#requirements)
- [Installation](#installation)
- [What gets installed](#what-gets-installed)
- [The live HUD wallpaper](#the-live-hud-wallpaper)
- [Terminal setup](#terminal-setup)
- [Customizing](#customizing)
- [Troubleshooting](#troubleshooting)
- [Uninstalling](#uninstalling)
- [Credits & license](#credits--license)

---

## Overview

RD-OS turns a stock Kubuntu / KDE Plasma 6 desktop into something that looks like the terminals from *Cyberpunk 2077*. It does not look like generic pink-and-purple "synthwave". Everything is built to match one palette and one shape language: black backgrounds, yellow headers, cut corners and monospaced readouts.

| Part | What it does |
|---|---|
| **Live HUD wallpaper** | Animated wallpaper with *real* data: CPU graph, RAM, swap and disk bars, network traffic, top processes, uptime, fan speed, battery, power draw in watts and a live system log. |
| **Color scheme** | `Night City 2077`. Coral text on black, cyan selections and a yellow active title bar. GTK apps (Chrome, Firefox, GIMP…) follow it through Breeze GTK. |
| **Global Theme** | `RD-OS // Radius Tech` in *System Settings → Colors & Themes → Global Theme*. It re-applies colors, Plasma style, decoration, icons and cursor in one click. Tick *Use desktop layout from theme* to also get the thin panel and HUD wallpaper. |
| **Boot splash** | RD-OS boot sequence shown while Plasma starts: yellow header, segmented progress bar and a log that reports OK step by step. |
| **Window decoration** | `RD-OS`: flat, sharp title bars with a **cut top-right corner**, uppercase Rajdhani titles without the trailing app name (`Home — Dolphin` → `HOME`), HUD tick marks, and a red hover on close. |
| **Glitch animation** | KWin effect `RD-OS Glitch`. Windows flash and jitter in, and switch off like a CRT when closed. It replaces the default *Scale* animation and can be changed in *System Settings → Window Management → Desktop Effects*. |
| **VS Code / VSCodium** | `RD-OS // Radius Tech` color theme tuned for long sessions: black UI with red accents, yellow only for the active tab, and readable warm text. Installed automatically if VS Code or VSCodium is present. |
| **Panel theme** | Thin (30 px), non-floating panel with sharp corners and a neon-yellow top edge. |
| **Login screen** | Custom SDDM theme: `RD-OS // AUTHENTICATION` panel with a **JACK IN** button. The panel shakes on a wrong password. |
| **Fonts** | [Rajdhani](https://fonts.google.com/specimen/Rajdhani) for the UI, [Share Tech Mono](https://fonts.google.com/specimen/Share+Tech+Mono) for terminals. |
| **Icons** | Papirus-Dark with **yellow** folders. |
| **Terminal** | kitty, Konsole and Yakuake themed alike, plus **fish** with a custom **starship** prompt, `eza`, `bat`, `fzf`, `zoxide` and a matching `btop` theme. |

---

## Screenshots

### Glitch window animation
Windows flash and jitter in, and switch off like an old CRT. Shown at real speed, then at 1/3 speed.

![Glitch animation](screenshots/glitch.gif)

### HUD wallpaper at 2560×1440
The HUD is resolution-independent and scales to any screen. [Full-size image](screenshots/hud-1440p.png).

![HUD at 1440p](screenshots/hud-1440p.png)

### On a real 1366×768 laptop, with the panel
![Desktop](screenshots/desktop.png)

### Boot splash
![Boot splash](screenshots/splash.png)

### Login screen (SDDM)
![Login screen](screenshots/login.png)

### Terminal: kitty + fish + starship + fastfetch
![Terminal](screenshots/terminal.png)

### VS Code with the RD-OS theme
Black UI with red accents, so there are no large yellow areas to tire your eyes on long sessions: yellow keywords, cyan functions, green strings and muted italic comments.

![VS Code](screenshots/vscode.png)

### btop with the matching theme
![btop](screenshots/btop.png)

### Palette
![Palette](screenshots/palette.png)

| Name | Hex | Used for |
|---|---|---|
| Void | `#08080c` | Backgrounds |
| Panel | `#1a1620` | Alternate rows, inactive tabs |
| Neon yellow | `#fcee0a` | Active title bars, headers, highlights |
| Coral | `#ff6056` | Normal text |
| Alert red | `#ff003c` | Frames, errors, warnings |
| Cyan | `#5ef6ff` | Selection, links, cursor, graphs |
| Toxic green | `#1ef0a0` | "Positive" states |
| Dim | `#964844` | Inactive / secondary text |

---

## Requirements

- **KDE Plasma 6**
- `sudo` rights, only for package installation and the login screen
- `curl` and `git` (used to fetch fonts and icons)

| Distro | Package install | Status |
|---|---|---|
| Kubuntu / Ubuntu / KDE neon / Debian | `apt` | ✅ Tested on Kubuntu 26.04 LTS, Plasma 6.6, Wayland |
| Arch Linux / EndeavourOS / Manjaro | `pacman` | ✅ All packages available. Installer verified in a container |
| Fedora KDE | `dnf` | ⚠️ All packages except `starship`. [Install it manually](https://starship.rs/guide/#step-1-install-starship). Installer verified in a container |
| openSUSE | `zypper` | 🧪 Supported by the installer, untested |
| Anything else | n/a | Use `--no-packages` and install the packages yourself |

"Verified in a container" means the installer and HUD data script ran cleanly on that distro. It does not mean a full Plasma session was tested there. If you run it on real hardware, please [open an issue](../../issues/new/choose) with your result.

> **Plasma 5 is not supported.** The HUD wallpaper and login theme use Plasma 6 / Qt 6 APIs.

---

## Installation

```bash
git clone https://github.com/brs-aydin/radius-tech-cyberpunk-theme.git
cd radius-tech-cyberpunk-theme
./install.sh
```

Then **log out and back in** so the fonts, login screen and Yakuake autostart take effect.

### Options

| Flag | Skips |
|---|---|
| `--no-packages` | `apt` package installation |
| `--no-sddm` | Login screen theme (with `--no-packages` too, no `sudo` is needed at all) |
| `--no-icons` | Papirus download / yellow folders |
| `--no-terminal` | kitty / Konsole / Yakuake / fish / starship / btop configs |

Example: theme the desktop only, without touching your terminal or login screen:

```bash
./install.sh --no-terminal --no-sddm
```

**Your existing config files are never silently overwritten.** If a file already exists and differs, it is renamed to `<file>.bak-<timestamp>` before the new one is copied in.

---

## What gets installed

```
~/.local/share/
├── color-schemes/NightCity2077.colors        # color scheme
├── plasma/desktoptheme/NightCity2077/        # sharp panel with yellow edge
├── kwin/decorations/kwin4_decoration_qml_rdos/ # cut-corner window decoration (QML)
├── kwin/effects/rdos_glitch/                # glitch open / CRT close animation (JS)
├── plasma/look-and-feel/org.radiustech.rdos/ # Global Theme + boot splash
├── plasma/wallpapers/org.nightcity.hud/      # live HUD wallpaper (QML + data script + fonts)
├── wallpapers/radius-tech.png                # static fallback wallpaper
├── fonts/rd-os/                              # Rajdhani, Share Tech Mono, Nerd symbols
├── icons/Papirus, Papirus-Dark               # icons (yellow folders)
└── konsole/NightCity2077.{profile,colorscheme}

~/.config/
├── kitty/kitty.conf
├── fish/config.fish
├── starship.toml
├── btop/themes/nightcity.theme
└── yakuakerc

/usr/share/sddm/themes/nightcity2077/          # login screen      (sudo)
/etc/sddm.conf.d/zz-rd-os.conf                 # selects the theme (sudo)
```

Everything except the login screen lives in your home directory, so **normal system updates will not reset it**.

---

## The live HUD wallpaper

The wallpaper is a native Plasma wallpaper plugin written in QML (`org.nightcity.hud`). Every 3 seconds it reads data from its bundled `contents/code/sysinfo.sh`, which only reads `/proc`, `/sys`, `df`, `ps`, `journalctl` and the `upower` battery history. Nothing is sent anywhere.

| Area | Shows |
|---|---|
| Header | Your title (default `RADIUS TECH`) with random glitch, `TAG // user@host` |
| Clock | Time with seconds, date |
| `// SYSTEM.INFO` | Kernel, uptime, load average and core count, process count, network interface and IP, fan RPM, power draw in watts (measured on battery, `~` estimated on AC) and battery |
| `// SYS.LOG` | Last lines of the system journal |
| `// CPU.LOAD` | Usage % and a 3-minute scrolling graph |
| Bars | Memory, swap and root-disk usage (turn red above 85 %) |
| `// NET.TRAFFIC` | Live download / upload speed and graph |
| `// ACTIVE.PROCESSES` | Top processes by CPU |

**It is built to be light.** It was developed on a 2-core laptop, so the HUD:
- uses **no infinite QML animations**, which would force a full-screen redraw at 60 fps;
- runs the scan-line sweep in short bursts at ~12 fps, with idle pauses in between;
- polls data every 3 s.

Measured overhead is about **4 % of one CPU core** in `plasmashell`.

**Privacy:** MAC addresses in the log panel are masked as `XX:XX:XX:XX:XX:XX`. That way, screenshots and screen shares don't leak device IDs.

To switch between the HUD and the static image: *right-click the desktop → Configure Desktop and Wallpaper → Wallpaper type* → **Radius Tech HUD** or **Image**.

---

## Terminal setup

The installer makes **kitty** the default terminal and launches **fish** from kitty, Konsole and Yakuake. Your **login shell stays bash**, so system scripts keep working.

**Prompt (starship):**

```
▌ user@host  ~/projects/app   main ✖ 1
 >
```

User and host sit in a yellow block, followed by the path, git branch and status, language versions, the duration of slow commands and the exit code.

**Shortcuts and aliases:**

| Key / command | Action |
|---|---|
| `F12` | Drop-down terminal (Yakuake) |
| `Ctrl+Shift+Enter` | Split the kitty window |
| `Ctrl+Shift+←/→/↑/↓` | Move between splits |
| `Ctrl+Shift+Z` | Zoom the current split (toggle) |
| `Ctrl+R` | Fuzzy-search history (fzf) |
| `z <name>` | Jump to a frequently used directory (zoxide) |
| `ls`, `ll`, `la`, `tree` | `eza` with icons and git status |
| `cat` | `bat` with syntax highlighting |
| `btop` | Themed system monitor |

---

## Customizing

**Change the title, tag or hide the log.** No file editing is needed.
*Right-click the desktop → Configure Desktop and Wallpaper → Radius Tech HUD*:

| Setting | Default | Effect |
|---|---|---|
| Title | `RADIUS TECH` | Big yellow header. Long titles shrink automatically to fit. |
| Tag | `RD-OS` | Shown as `TAG // user@host` |
| Show the live system log panel | on | Turn it off before screen sharing if you prefer |

The static fallback wallpaper can be regenerated with any name:

```bash
python3 wallpaper/make-wallpaper.py "YOUR NAME" ~/.local/share/wallpapers/radius-tech.png
```

**Change colors.** The hex values in the [palette](#palette) table appear in every config file. Search and replace across the repository, then re-run `./install.sh`.

---

## Troubleshooting

**The wallpaper is plain black / blank.**
Check the log:
```bash
journalctl --user -b | grep -i nightcity
```
The plugin targets Plasma 6. After a major Plasma upgrade the QML API may change.

**The HUD's temperature looks scary on AMD APUs.**
On some older AMD chips, `k10temp` reports *Tctl*. That is a control value for fan management, not a real temperature. For this reason the HUD shows **fan RPM** instead.

**The POWER row shows `~` in front of the watts, or just `AC`.**
Laptops only measure their power draw through the battery. Unplugged, the HUD shows that real discharge rate (what the whole machine draws). Plugged in there is nothing to measure, so the value is an estimate marked with `~`: it takes the range your laptop really drew on battery (from the `upower` history in `/var/lib/upower`) and scales it with the current CPU load. It ignores screen brightness and GPU load, so treat it as a rough figure. If the laptop has never run on battery, or on a desktop, the row just says `AC`.

**Icons/glyphs show as boxes in the terminal.**
The installer downloads *Symbols Nerd Font*. Run `fc-cache -f` and restart the terminal.

**Login screen didn't change.**
Make sure no other file in `/etc/sddm.conf.d/` sorts after `zz-rd-os.conf` and sets `Current=`. You can preview the theme without logging out:
```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/nightcity2077
```

---

## Uninstalling

1. *System Settings → Colors & Themes* → choose **Breeze** for global theme, colors, Plasma style and icons.
2. *Right-click desktop → Configure Desktop and Wallpaper* → wallpaper type **Image**.
3. Remove the login theme:
   ```bash
   sudo rm -rf /usr/share/sddm/themes/nightcity2077 /etc/sddm.conf.d/zz-rd-os.conf
   ```
4. Restore any `*.bak-<timestamp>` config files the installer created.

---

## Credits & license

- **Fonts:** [Rajdhani](https://github.com/itfoundry/rajdhani) (Indian Type Foundry) and [Share Tech Mono](https://fonts.google.com/specimen/Share+Tech+Mono) (Carrois Type Design), both under the SIL Open Font License 1.1. License texts are in `sddm/nightcity2077/fonts/`.
- **Icons:** [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme), GPL-3.0, downloaded at install time.
- **Glyphs:** [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) symbols, MIT, downloaded at install time.

The theme's own code and artwork are released under the [MIT License](LICENSE).

**AI disclosure:** most of the code in this repository was written with the help of an AI assistant (Claude by Anthropic). Baris Aydin set the direction, made the design decisions, and tested everything on real hardware: an ASUS VivoBook with an AMD A9-9425. If you spot something wrong, please [open an issue](../../issues/new/choose).

*This is a fan-made theme inspired by the visual style of Cyberpunk 2077. It is not affiliated with or endorsed by CD PROJEKT RED and contains no assets from the game.*

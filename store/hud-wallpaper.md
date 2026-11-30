# Radius Tech HUD: live cyberpunk wallpaper

**Category:** Plasma 6 Wallpaper Plugins
**Tags:** cyberpunk, hud, system monitor, animated, live

## Short description
An animated Cyberpunk 2077-inspired HUD wallpaper that shows your real system data.

## Description
Your wallpaper becomes a live system dashboard in the style of the Cyberpunk 2077 terminals.

LIVE DATA, UPDATED EVERY 3 SECONDS
- CPU load with a 3-minute scrolling graph
- Memory, swap and disk bars that turn red above 85 %
- Network download / upload speed and graph
- Top processes by CPU
- Kernel, uptime, load average, process count, IP, fan RPM, battery
- Live system log (MAC addresses are masked)

LOOKS
- Neon yellow, coral and cyan on black, with sharp cut corners
- Random glitch effect on the title and a periodic scan-line sweep
- Scales to any resolution, from 1366×768 to 4K

SETTINGS (right-click desktop → Configure Desktop and Wallpaper)
- Title: put your own name in the big header. Long names shrink to fit.
- Tag: the "RD-OS // user@host" label
- Privacy: hide the system log panel before screen sharing

LIGHTWEIGHT
Built on a 2-core laptop. It uses no infinite animations, and the scan effect runs in short bursts. Measured cost is about 4 % of one CPU core.

Fonts (Rajdhani, Share Tech Mono, OFL) are bundled, so nothing else needs to be installed. The data comes from a small bundled script that only reads /proc, /sys, df, ps and journalctl. Nothing is sent anywhere.

Part of the full RD-OS desktop theme (login screen, panel, terminal, icons):
https://github.com/brs-aydin/radius-tech-cyberpunk-theme

Fan-made, inspired by the visual style of Cyberpunk 2077. Not affiliated with CD PROJEKT RED. Contains no game assets.

Built with the help of an AI assistant (Claude by Anthropic). Design direction, testing on real hardware and final decisions by Baris Aydin.

## Changelog
1.1.1: Corner brackets no longer overlap text.
1.1.0: Settings page (title, tag, log toggle), bundled fonts and data script, MAC masking, auto-fitting title.

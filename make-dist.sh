#!/usr/bin/env bash
# Builds the KDE Store / GitHub release packages into dist/
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
V="$(python3 -c 'import json; print(json.load(open("plasma/wallpapers/org.nightcity.hud/metadata.json"))["KPlugin"]["Version"])')"
rm -rf dist; mkdir -p dist
tarit() { tar --sort=name --owner=0 --group=0 --numeric-owner -czf "dist/$1" -C "$2" "$3"; echo "dist/$1"; }
tarit "radius-tech-hud-wallpaper-$V.tar.gz" plasma/wallpapers org.nightcity.hud
tarit "rd-os-sddm-theme-$V.tar.gz"          sddm               nightcity2077
tarit "rd-os-window-decoration-$V.tar.gz"  kwin/decoration     kwin4_decoration_qml_rdos
tarit "rd-os-glitch-effect-$V.tar.gz"     kwin/effect         rdos_glitch
tarit "rd-os-global-theme-$V.tar.gz"      plasma/look-and-feel org.radiustech.rdos
tarit "rd-os-plasma-style-$V.tar.gz"         plasma/desktoptheme NightCity2077
cp colors/NightCity2077.colors "dist/NightCity2077.colors"; echo dist/NightCity2077.colors
# Konsole: drop "Command=fish" so the profile works for people without fish
k="$(mktemp -d)"; mkdir "$k/rd-os-konsole"
cp konsole/NightCity2077.colorscheme konsole/NightCity2077.profile "$k/rd-os-konsole/"
sed -i '/^Command=/d' "$k/rd-os-konsole/NightCity2077.profile"
tarit "rd-os-konsole-$V.tar.gz" "$k" rd-os-konsole; rm -rf "$k"
python3 vscode/build-vsix.py vscode/rd-os-theme "dist/rd-os-vscode-theme-$V.vsix"

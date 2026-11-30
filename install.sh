#!/usr/bin/env bash
# RD-OS // Radius Tech — Cyberpunk desktop for KDE Plasma 6
# Installs the color scheme, panel theme, live HUD wallpaper, fonts, icons,
# terminal setup (kitty / Konsole / Yakuake + fish + starship) and the SDDM login theme.
#
# Usage: ./install.sh [--no-packages] [--no-sddm] [--no-icons] [--no-terminal]
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"
NO_APPLY="${NO_APPLY:-0}"   # set NO_APPLY=1 to only copy files (no live session changes)

PACKAGES=1 SDDM=1 ICONS=1 TERMINAL=1
for a in "$@"; do
  case "$a" in
    --no-packages) PACKAGES=0 ;;
    --no-sddm)     SDDM=0 ;;
    --no-icons)    ICONS=0 ;;
    --no-terminal) TERMINAL=0 ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 1 ;;
  esac
done

Y=$'\e[1;38;2;252;238;10m' C=$'\e[38;2;94;246;255m' R=$'\e[38;2;255;96;86m' N=$'\e[0m'
step() { printf '%s▌ %s%s\n' "$Y" "$1" "$N"; }
info() { printf '  %s%s%s\n' "$C" "$1" "$N"; }
warn() { printf '  %s! %s%s\n' "$R" "$1" "$N"; }

# copy a file/dir, backing up anything already there
put() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && ! diff -rq "$src" "$dst" >/dev/null 2>&1; then
    mv "$dst" "$dst.bak-$STAMP"; info "backup: $dst.bak-$STAMP"
  fi
  rm -rf "$dst"; cp -r "$src" "$dst"
}
apply() { [ "$NO_APPLY" = 1 ] || "$@" || warn "failed: $*"; }
has() { command -v "$1" >/dev/null 2>&1; }
# qdbus is named differently across distros (qdbus6 on Debian/Ubuntu/Arch, qdbus-qt6 on Fedora)
QDBUS="$(command -v qdbus6 || command -v qdbus-qt6 || command -v qdbus || echo qdbus6)"
CHANGEICONS="$(ls /usr/lib/*/libexec/plasma-changeicons /usr/libexec/plasma-changeicons /usr/lib/libexec/plasma-changeicons 2>/dev/null | head -1 || true)"

# ---------------------------------------------------------------- packages
if [ "$PACKAGES" = 1 ]; then
  pkgs=(curl git)
  [ "$TERMINAL" = 1 ] && pkgs+=(kitty yakuake fish starship fzf bat eza zoxide btop fastfetch)
  if has apt-get; then
    step "Installing packages with apt (sudo)"
    sudo apt-get update -q
    pkg_install() { sudo apt-get install -y -q "$1" >/dev/null; }
  elif has pacman; then
    step "Installing packages with pacman (sudo)"
    sudo pacman -Sy --noconfirm >/dev/null
    pkg_install() { sudo pacman -S --needed --noconfirm "$1" >/dev/null; }
  elif has dnf; then
    step "Installing packages with dnf (sudo)"
    pkg_install() { sudo dnf install -y -q "$1" >/dev/null; }
  elif has zypper; then
    step "Installing packages with zypper (sudo)"
    pkg_install() { sudo zypper --non-interactive install "$1" >/dev/null; }
  else
    warn "no supported package manager found (apt, pacman, dnf, zypper); install these yourself: ${pkgs[*]}"
    pkg_install() { return 1; }
  fi
  for p in "${pkgs[@]}"; do
    pkg_install "$p" && info "$p" || warn "could not install $p (not in your repos? install it manually)"
  done
  if [ "$TERMINAL" = 1 ] && ! has starship; then
    warn "starship is not packaged on this distro (e.g. Fedora): see https://starship.rs/guide/#step-1-install-starship"
  fi
fi

# ---------------------------------------------------------------- fonts
step "Fonts: Rajdhani, Share Tech Mono, Symbols Nerd Font"
FD="$DATA/fonts/rd-os"; mkdir -p "$FD"
GF=https://github.com/google/fonts/raw/main/ofl
for f in rajdhani/Rajdhani-Regular.ttf rajdhani/Rajdhani-Medium.ttf rajdhani/Rajdhani-SemiBold.ttf \
         rajdhani/Rajdhani-Bold.ttf sharetechmono/ShareTechMono-Regular.ttf; do
  [ -f "$FD/${f##*/}" ] || curl -fsSL -o "$FD/${f##*/}" "$GF/$f" || warn "download failed: $f"
done
if [ ! -f "$FD/SymbolsNerdFontMono-Regular.ttf" ]; then
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/s.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.tar.xz \
    && tar -xf "$tmp/s.tar.xz" -C "$tmp" && cp "$tmp"/SymbolsNerdFont*-Regular.ttf "$FD/" || warn "Nerd symbols download failed"
  rm -rf "$tmp"
fi
fc-cache -f "$FD" >/dev/null

# ---------------------------------------------------------------- plasma look
step "Color scheme, panel theme, window decoration, GTK"
put "$DIR/colors/NightCity2077.colors" "$DATA/color-schemes/NightCity2077.colors"
put "$DIR/plasma/desktoptheme/NightCity2077" "$DATA/plasma/desktoptheme/NightCity2077"
put "$DIR/kwin/decoration/kwin4_decoration_qml_rdos" "$DATA/kwin/decorations/kwin4_decoration_qml_rdos"
put "$DIR/kwin/effect/rdos_glitch" "$DATA/kwin/effects/rdos_glitch"
put "$DIR/plasma/look-and-feel/org.radiustech.rdos" "$DATA/plasma/look-and-feel/org.radiustech.rdos"
apply plasma-apply-colorscheme NightCity2077
apply plasma-apply-desktoptheme NightCity2077
if [ "$NO_APPLY" != 1 ]; then
  kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme kwin4_decoration_qml_rdos
  # GTK apps (Chrome, Firefox, GIMP...) follow the color scheme through Breeze GTK
  "$QDBUS" org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme Breeze >/dev/null 2>&1 || true
  kwriteconfig6 --file kdeglobals --group General --key font "Rajdhani,11,-1,5,57,0,0,0,0,0,Medium"
  kwriteconfig6 --file kdeglobals --group General --key menuFont "Rajdhani,11,-1,5,57,0,0,0,0,0,Medium"
  kwriteconfig6 --file kdeglobals --group General --key toolBarFont "Rajdhani,10,-1,5,57,0,0,0,0,0,Medium"
  kwriteconfig6 --file kdeglobals --group General --key smallestReadableFont "Rajdhani,9,-1,5,57,0,0,0,0,0,Medium"
  kwriteconfig6 --file kdeglobals --group General --key fixed "Share Tech Mono,11,-1,5,50,0,0,0,0,0"
  kwriteconfig6 --file kdeglobals --group WM --key activeFont "Rajdhani,11,-1,5,75,0,0,0,0,0,Bold"
  kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Breeze_Light
  # RD-OS boot splash (the whole look can also be re-applied from System Settings → Global Theme)
  kwriteconfig6 --file ksplashrc --group KSplash --key Theme org.radiustech.rdos
  # glitch open/close animation replaces the default "Scale" animation (same exclusive category)
  kwriteconfig6 --file kwinrc --group Plugins --key scaleEnabled false
  kwriteconfig6 --file kwinrc --group Plugins --key fadeEnabled false
  kwriteconfig6 --file kwinrc --group Plugins --key rdos_glitchEnabled true
  "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  "$QDBUS" org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect scale >/dev/null 2>&1 || true
  "$QDBUS" org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect rdos_glitch >/dev/null 2>&1 || true
fi

# ---------------------------------------------------------------- icons
if [ "$ICONS" = 1 ]; then
  step "Icons: Papirus-Dark with yellow folders"
  if [ ! -d "$DATA/icons/Papirus-Dark" ]; then
    tmp="$(mktemp -d)"
    git clone -q --depth 1 https://github.com/PapirusDevelopmentTeam/papirus-icon-theme.git "$tmp/p" \
      && mkdir -p "$DATA/icons" && cp -a "$tmp/p/Papirus" "$tmp/p/Papirus-Dark" "$DATA/icons/" || warn "Papirus download failed"
    rm -rf "$tmp"
  fi
  # repoint the blue folder symlinks to the yellow variants
  n=0
  while IFS= read -r f; do
    t="$(readlink "$f")"; nt="${t/-blue/-yellow}"
    [ -e "$(dirname "$f")/$nt" ] && ln -sfn "$nt" "$f" && n=$((n+1))
  done < <(find "$DATA/icons/Papirus" -path '*/places/*' -type l \( -lname 'folder-blue*' -o -lname 'user-blue*' \) 2>/dev/null)
  info "$n folder icons switched to yellow"
  [ "$NO_APPLY" = 1 ] || kwriteconfig6 --file kdeglobals --group Icons --key Theme Papirus-Dark
  [ "$NO_APPLY" = 1 ] || [ -z "$CHANGEICONS" ] || "$CHANGEICONS" Papirus-Dark >/dev/null 2>&1 || true
fi

# ---------------------------------------------------------------- wallpaper
step "Wallpapers: live HUD + static fallback"
put "$DIR/plasma/wallpapers/org.nightcity.hud" "$DATA/plasma/wallpapers/org.nightcity.hud"
put "$DIR/wallpaper/radius-tech.png" "$DATA/wallpapers/radius-tech.png"
if [ "$NO_APPLY" != 1 ]; then
  plasma-apply-wallpaperimage "$DATA/wallpapers/radius-tech.png" >/dev/null || true
  "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
    'desktops().forEach(function(d){d.wallpaperPlugin="org.nightcity.hud"});
     panels().forEach(function(p){p.height=30; p.floating=false;});' >/dev/null || warn "could not switch wallpaper/panel"
fi

# ---------------------------------------------------------------- terminal
if [ "$TERMINAL" = 1 ]; then
  step "Terminal: Konsole, kitty, Yakuake, fish, starship, btop"
  put "$DIR/konsole/NightCity2077.colorscheme" "$DATA/konsole/NightCity2077.colorscheme"
  put "$DIR/konsole/NightCity2077.profile" "$DATA/konsole/NightCity2077.profile"
  has fish || sed -i '/^Command=/d' "$DATA/konsole/NightCity2077.profile"
  put "$DIR/kitty/kitty.conf" "$CONF/kitty/kitty.conf"
  put "$DIR/fish/config.fish" "$CONF/fish/config.fish"
  put "$DIR/starship/starship.toml" "$CONF/starship.toml"
  put "$DIR/btop/themes/nightcity.theme" "$CONF/btop/themes/nightcity.theme"
  if [ -f "$CONF/btop/btop.conf" ]; then sed -i 's/^color_theme.*/color_theme = "nightcity"/' "$CONF/btop/btop.conf"
  else printf 'color_theme = "nightcity"\ntheme_background = True\nrounded_corners = False\n' > "$CONF/btop/btop.conf"; fi
  put "$DIR/yakuake/yakuakerc" "$CONF/yakuakerc"
  if [ "$NO_APPLY" != 1 ]; then
    kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile NightCity2077.profile
    if has kitty; then
      kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
      kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop
    fi
    if has yakuake && [ -f /usr/share/applications/org.kde.yakuake.desktop ]; then
      mkdir -p "$CONF/autostart"; cp /usr/share/applications/org.kde.yakuake.desktop "$CONF/autostart/"
    fi
  fi
fi

# ---------------------------------------------------------------- editors
# install through the editor's own CLI so it is registered (plain folder copies are ignored by recent VS Code)
for cli in code codium; do
  if has "$cli"; then
    step "VS Code theme ($cli)"
    vsix="$(mktemp -d)/rd-os-theme.vsix"
    if python3 "$DIR/vscode/build-vsix.py" "$DIR/vscode/rd-os-theme" "$vsix" >/dev/null && \
       [ "$NO_APPLY" != 1 ] && "$cli" --install-extension "$vsix" --force >/dev/null 2>&1; then
      info "installed; select it with Ctrl+K Ctrl+T → RD-OS // Radius Tech"
    else
      [ "$NO_APPLY" = 1 ] || warn "could not install the VS Code theme with $cli"
    fi
    rm -rf "$(dirname "$vsix")"
  fi
done

# ---------------------------------------------------------------- login screen
if [ "$SDDM" = 1 ]; then
  step "SDDM login theme (sudo)"
  sudo rm -rf /usr/share/sddm/themes/nightcity2077
  sudo cp -r "$DIR/sddm/nightcity2077" /usr/share/sddm/themes/nightcity2077
  sudo chmod -R a+rX /usr/share/sddm/themes/nightcity2077
  sudo mkdir -p /etc/sddm.conf.d
  printf '[Theme]\nCurrent=nightcity2077\n\n[General]\nInputMethod=\n' | sudo tee /etc/sddm.conf.d/zz-rd-os.conf >/dev/null
fi

step "Done. Log out and back in to see everything (fonts, login screen, Yakuake on F12)."

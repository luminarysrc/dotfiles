#!/usr/bin/env bash
# Apply these dotfiles to the current user. Existing files are backed up first.
# Usage: ./install.sh            (user-level only; for root-level bits see system/install-system.sh)
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
BK="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

say() { printf '\e[34m::\e[0m %s\n' "$*"; }

# 1. Config files, backing up whatever they replace.
say "configs (backup in $BK)"
cd "$REPO/home"
find . -type f | while read -r f; do
  t="$HOME/${f#./}"
  if [ -e "$t" ]; then mkdir -p "$BK/$(dirname "${f#./}")"; cp -L "$t" "$BK/${f#./}"; fi
  mkdir -p "$(dirname "$t")"
  if [ "${f#./}" = ".config/caelestia/shell.json" ] && [ -e "$t" ]; then
    # Keep this machine's private calendar URLs; the repo copy has them blanked.
    python3 - "$f" "$t" <<'EOF'
import json,sys
new=json.load(open(sys.argv[1])); old=json.load(open(sys.argv[2]))
urls={s.get("name"):s.get("url","") for s in old.get("services",{}).get("calendarSources",[])}
for s in new.get("services",{}).get("calendarSources",[]): s["url"]=urls.get(s.get("name"),"")
json.dump(new,open(sys.argv[2],"w"),indent=4); open(sys.argv[2],"a").write("\n")
EOF
  else
    cp "$f" "$t"
  fi
  grep -qF '@HOME@' "$t" && sed -i "s|@HOME@|$HOME|g" "$t"
done
cd "$REPO"

# 2. Caelestia QML patches (skipped if already applied or if Caelestia changed that file).
QS="$HOME/.config/quickshell/caelestia"
if [ -d "$QS" ]; then
  say "caelestia patches"
  for p in patches/*.patch; do
    f=$(sed -n 's|^+++ b/||p' "$p" | head -1)
    [ -f "$QS/$f.orig" ] || cp "$QS/$f" "$QS/$f.orig"
    if patch -d "$QS" -p1 --dry-run -N -s < "$p" >/dev/null 2>&1; then
      patch -d "$QS" -p1 -N -s < "$p" && echo "   applied $f"
    else
      echo "   skipped $f (already applied or upstream changed it)"
    fi
  done
fi

# 3. Fonts (Google Fonts, OFL) and cursor (Bibata, GPL), downloaded rather than stored here.
say "fonts + cursor"
FD="$HOME/.local/share/fonts/material"; mkdir -p "$FD"
for spec in googlesansflex roboto golostext; do
  curl -sf "https://api.github.com/repos/google/fonts/contents/ofl/$spec" \
    | python3 -c 'import sys,json;[print(e["download_url"]) for e in json.load(sys.stdin) if e["name"].endswith(".ttf")]' \
    | while read -r u; do n=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.unquote(sys.argv[1].rsplit("/",1)[1]))' "$u"); [ -f "$FD/$n" ] || curl -sfL -o "$FD/$n" "$u"; done
done
fc-cache -f >/dev/null
if [ ! -d "$HOME/.icons/Bibata-Modern-Classic" ]; then
  tmp=$(mktemp -d); curl -sfL -o "$tmp/b.tar.xz" https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Classic.tar.xz
  mkdir -p "$HOME/.icons"; tar -xJf "$tmp/b.tar.xz" -C "$HOME/.icons"; rm -rf "$tmp"
fi

# 4. KDE / KWin settings.
say "KDE settings"
kw() { kwriteconfig6 "$@"; }
G="Google Sans Flex,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kw --group General --key font "$G"; kw --group General --key menuFont "$G"
kw --group General --key toolBarFont "Google Sans Flex,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kw --group General --key smallestReadableFont "Google Sans Flex,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kw --group WM --key activeFont "Google Sans Flex,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"
plasma-apply-cursortheme Bibata-Modern-Classic >/dev/null 2>&1 || true
K="kw --file kwinrc"
$K --group Round-Corners --key Size 16; $K --group Round-Corners --key InactiveCornerRadius 16
$K --group Round-Corners --key DisableRoundMaximize true; $K --group Round-Corners --key DisableRoundTile true
$K --group Round-Corners --key DisableRoundFullScreen true
$K --group Effect-better-blur-dx --key CornerRadius 16; $K --group Effect-better-blur-dx --key BlurMenus true
$K --group Effect-better-blur-dx --key BlurDocks true; $K --group Effect-better-blur-dx --key BlurMatching true
$K --group Effect-better-blur-dx --key WindowClasses "$(printf 'foot\ndolphin\nsystemsettings')"
if [ -e /usr/lib64/qt6/plugins/kwin/effects/plugins/better_blur_dx.so ]; then
  $K --group Plugins --key blurEnabled false; $K --group Plugins --key better_blur_dxEnabled true
fi
[ -e /usr/lib64/qt6/plugins/kwin/effects/plugins/kwin4_effect_shapecorners.so ] && $K --group Plugins --key kwin4_effect_shapecornersEnabled true
if [ -e /usr/lib64/qt6/plugins/org.kde.kdecoration3/org.kde.klassy.so ]; then
  $K --group org.kde.kdecoration2 --key library org.kde.klassy; $K --group org.kde.kdecoration2 --key theme Klassy
fi
qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true

# 5. Zen: memory prefs + wallpaper-coloured chrome and YouTube Music.
ZP=$(sed -n 's/^Default=\(.*Default (release)\)$/\1/p' "$HOME/.zen/profiles.ini" 2>/dev/null | head -1)
if [ -n "$ZP" ]; then
  say "Zen profile $ZP"
  Z="$HOME/.zen/$ZP"; mkdir -p "$Z/chrome"
  cp zen/user.js "$Z/"; cp zen/chrome/*.css "$Z/chrome/"
  ln -sf "$HOME/.local/state/caelestia/theme/zen-colors.css" "$Z/chrome/caelestia-colors.css"
  ln -sf "$HOME/.local/state/caelestia/theme/ytmusic.css" "$Z/chrome/caelestia-ytmusic.css"
fi

# 6. Flatpak theming.
say "flatpak"
flatpak override --user --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro \
  --filesystem=xdg-config/kdeglobals:ro --filesystem=xdg-data/color-schemes:ro \
  --filesystem=~/.icons:ro --filesystem=xdg-data/icons:ro \
  --env=XCURSOR_PATH="$HOME/.icons:/run/host/user-share/icons:/run/host/share/icons" \
  --env=XCURSOR_THEME=Bibata-Modern-Classic --env=XCURSOR_SIZE=24 || true
# Teams for Linux reads the Caelestia-rendered teams.css (customCSSLocation in its config.json).
flatpak override --user --filesystem="$HOME/.local/state/caelestia/theme:ro" com.github.IsmaelMartinez.teams_for_linux 2>/dev/null || true

# MangoHud reads the Caelestia-rendered config (colours follow the wallpaper).
mkdir -p "$HOME/.config/MangoHud" && ln -sf "$HOME/.local/state/caelestia/theme/MangoHud.conf" "$HOME/.config/MangoHud/MangoHud.conf"

say "done. Change the wallpaper once (or log out/in) so Caelestia renders the colour templates."

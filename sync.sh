#!/usr/bin/env bash
# Copy the live configs into this repo (secrets stripped), then review with `git diff` and commit.
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO"

# Files kept as-is, relative to $HOME.
FILES=(
  .config/kitty/kitty.conf
  .config/foot/foot.ini
  .config/fish/config.fish
  .config/fish/conf.d/starship-caelestia-refresh.fish
  .config/fish/functions/fish_greeting.fish
  .config/fish/functions/fix_konsole_colors.fish
  .config/starship.toml
  .config/fastfetch/config.jsonc
  .config/fastfetch/caelestia-logo.txt
  .config/darklyrc
  .config/btop/btop.conf
  .config/cava/config
  .config/caelestia/cli.json
  .config/caelestia/keybinds.json
  .config/caelestia/monitors/HDMI-A-1/shell.json
  .config/klassy/klassyrc
  .config/gamemode.ini
  .config/fontconfig/conf.d/60-google-sans-cyrillic.conf
  .config/gtk-3.0/settings.ini
  .config/gtk-4.0/settings.ini
  .icons/default/index.theme
  .local/bin/caelestia-telegram
  .local/share/caelestia-telegram/colors.wt-constants
  .local/share/caelestia-telegram/LICENSE.wal-telegram
  .var/app/com.github.IsmaelMartinez.teams_for_linux/config/teams-for-linux/config.json
)
rm -rf home && mkdir -p home
for f in "${FILES[@]}"; do
  [ -e "$HOME/$f" ] || { echo "missing: $f"; continue; }
  mkdir -p "home/$(dirname "$f")"; cp -L "$HOME/$f" "home/$f"
done
cp -r "$HOME/.config/caelestia/templates" home/.config/caelestia/

# Caelestia shell.json without private calendar feed URLs (install.sh keeps the machine's own).
python3 - "$HOME/.config/caelestia/shell.json" home/.config/caelestia/shell.json <<'EOF'
import json,sys
d=json.load(open(sys.argv[1]))
for s in d.get("services",{}).get("calendarSources",[]): s["url"]=""
# Drop chat/history state kept by the AI sidebar and similar (any key mentioning history).
def scrub(o):
    if isinstance(o,dict):
        for k in [k for k in o if "history" in k.lower()]: del o[k]
        for v in o.values(): scrub(v)
    elif isinstance(o,list):
        for v in o: scrub(v)
scrub(d)
json.dump(d,open(sys.argv[2],"w"),indent=4); open(sys.argv[2],"a").write("\n")
EOF

# Zen profile bits (profile folder name differs per machine).
ZP=$(sed -n 's/^Default=\(.*Default (release)\)$/\1/p' "$HOME/.zen/profiles.ini" | head -1)
mkdir -p zen/chrome
cp "$HOME/.zen/$ZP/user.js" zen/
cp "$HOME/.zen/$ZP/chrome/userChrome.css" "$HOME/.zen/$ZP/chrome/userContent.css" zen/chrome/


# Local patches to Caelestia's QML, as unified diffs against the *.orig copies.
QS="$HOME/.config/quickshell/caelestia"
rm -rf patches && mkdir -p patches
(cd "$QS" && find . -name '*.orig' | sort) | while read -r o; do
  f=${o%.orig}; name=$(echo "${f#./}" | tr / _).patch
  (cd "$QS" && diff -u --label "a/${f#./}" --label "b/${f#./}" "$o" "$f" > "$REPO/patches/$name" || true)
  [ -s "$REPO/patches/$name" ] || rm -f "$REPO/patches/$name"
done
# No absolute home paths in the repo; install.sh puts the real one back.
grep -rlF "$HOME" home zen 2>/dev/null | while read -r f; do sed -i "s|$HOME|@HOME@|g" "$f"; done
echo "synced. Review: git -C $REPO diff --stat"

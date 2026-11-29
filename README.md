<p align="center">
  <img src="assets/logo.svg" alt="dotfiles logo" width="128" height="128">
</p>

# dotfiles

Fedora 45 KDE + [Caelestia](https://github.com/caelestia-dots) shell. Everything follows the wallpaper's
Material You palette (Caelestia/matugen).

![Desktop: kitty with fastfetch and the Caelestia logo, frosted Dolphin, btop, desktop clock, dock](screenshots/desktop.webp)

Same windows, three wallpapers: the bar, btop, micro, fastfetch and the prompt all recolour.

| | | |
|---|---|---|
| ![Red wallpaper: btop, micro and fastfetch in red tones](screenshots/red.webp) | ![Green wallpaper: the same windows in green tones](screenshots/green.webp) | ![Dark ASCII-art wallpaper with the default palette](screenshots/dark.webp) |

## What's here

| Path | What |
|---|---|
| `home/` | Configs, mirrored relative to `$HOME`: kitty, foot, fish, starship, fastfetch, btop, Caelestia (`shell.json`, templates), Klassy, fontconfig, GTK, cursor |
| `home/.config/caelestia/templates/` | Extra colour templates Caelestia renders on every wallpaper change: Zen chrome, YouTube Music (in Zen), Teams for Linux, MangoHud, Starship palette, SDDM |
| `home/.local/bin/caelestia-telegram` | Builds a Telegram Desktop theme (colours + blurred wallpaper) from the scheme on every colour change; key map from [wal-telegram](https://github.com/guillaumeboehm/wal-telegram) (MIT) |
| `patches/` | Local changes to Caelestia's QML (dock look, subtle icon tint, borders, toasts) as diffs against upstream |
| `zen/` | Zen browser `user.js` (tab unloading) and `userChrome`/`userContent.css` |
| `system/` | Root-level setup: zram, service trimming, COPRs/packages, boot splash, GRUB theme, snapper |

Look: Google Sans Flex (Cyrillic falls back to Golos Text), JetBrains Mono Nerd Font, Bibata Modern Classic
cursor, YAMIS icons (monochrome; the dock tints them slightly with the accent), Klassy "Material" title bars,
16 px rounded corners + Better Blur DX, translucent Dolphin sidebar (Darkly), Caelestia logo in fastfetch.

## Use

```sh
./sync.sh                         # copy live configs into the repo (calendar URLs stripped), then git diff / commit
./install.sh                      # apply to this user (backs up replaced files to ~/.dotfiles-backup/)
sudo bash system/install-system.sh  # root bits on a fresh install, then reboot
sudo bash system/snapper-setup.sh   # snapshots only
```

After a Caelestia update overwrites the QML, run `./install.sh` again: the patches are re-applied, or skipped
with a message if upstream changed that file.

## Apps that follow the wallpaper:
- Caelestia shell (bar, dashboard, launcher, notifications)
- KDE Plasma + Qt apps (Dolphin, System Settings…)
- GTK apps
- kitty
- btop
- cava
- Starship
- fastfetch
- Zed
- VS Code
- Zen browser + YouTube Music
- Telegram
- Microsoft Teams
- MangoHud
- SDDM login screen

## Not stored

Private calendar feed URLs in `shell.json` (blanked by `sync.sh`, kept from the machine by `install.sh`),
fonts and the cursor (downloaded by `install.sh`), wallpapers.

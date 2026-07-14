#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "This restores user configuration into: $HOME"
read -r -p "Continue? [y/N] " answer
[[ "$answer" =~ ^[Yy]$ ]] || exit 0

cp -a "$ROOT/home/." "$HOME/"

if [[ -s "$ROOT/packages/apt-manual.txt" ]]; then
  sudo apt update
  # Some packages may be unavailable on another Ubuntu release.
  xargs -r sudo apt install -y < "$ROOT/packages/apt-manual.txt" || true
fi
if command -v code >/dev/null 2>&1 && [[ -s "$ROOT/packages/vscode-extensions.txt" ]]; then
  while IFS= read -r ext; do code --install-extension "$ext" || true; done < "$ROOT/packages/vscode-extensions.txt"
fi
if command -v flatpak >/dev/null 2>&1 && [[ -s "$ROOT/packages/flatpaks.txt" ]]; then
  while IFS= read -r app; do flatpak install -y flathub "$app" || true; done < "$ROOT/packages/flatpaks.txt"
fi
if command -v snap >/dev/null 2>&1 && [[ -s "$ROOT/packages/snaps.txt" ]]; then
  while IFS= read -r app; do sudo snap install "$app" || true; done < "$ROOT/packages/snaps.txt"
fi
if command -v dconf >/dev/null 2>&1; then
  [[ -s "$ROOT/desktop/gnome.dconf" ]] && dconf load /org/gnome/ < "$ROOT/desktop/gnome.dconf"
  [[ -s "$ROOT/desktop/gtk.dconf" ]] && dconf load /org/gtk/ < "$ROOT/desktop/gtk.dconf"
fi

echo "Restore complete. Log out and back in to apply all desktop settings."

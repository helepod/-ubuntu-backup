#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILES="$ROOT/home"
LISTS="$ROOT/packages"
mkdir -p "$FILES/.config" "$FILES/.ssh" "$LISTS"

copy_file() {
  local src="$HOME/$1" dst="$FILES/$1"
  if [[ -f "$src" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
  else
    rm -f "$dst"
  fi
}

copy_dir() {
  local src="$HOME/$1" dst="$FILES/$1"
  if [[ -d "$src" ]]; then
    rm -rf "$dst"
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
  else
    rm -rf "$dst"
  fi
}

capture_optional() {
  local output="$1"
  shift
  local tmp="${output}.tmp"
  if "$@" > "$tmp" 2>/dev/null; then
    mv "$tmp" "$output"
  else
    rm -f "$tmp"
    echo "Warning: could not update ${output#"$ROOT/"}" >&2
  fi
}

for item in \
  .bashrc .bash_aliases .bash_logout .profile .gitconfig \
  .config/gtk-3.0 .config/gtk-4.0 .config/ibus .config/mpv \
  .config/nautilus .config/org.gnome.Ptyxis .config/tiling-assistant \
  .config/mimeapps.list .config/user-dirs.dirs; do
  if [[ -d "$HOME/$item" ]]; then copy_dir "$item"; else copy_file "$item"; fi
done

# SSH client preferences and public keys only. Private keys are never copied.
copy_file .ssh/config
while IFS= read -r -d '' key; do
  rel="${key#"$HOME/"}"
  copy_file "$rel"
done < <(find "$HOME/.ssh" -maxdepth 1 -type f -name '*.pub' -print0 2>/dev/null)

# VS Code preferences, snippets and extension names (not caches/extensions themselves).
copy_file .config/Code/User/settings.json
copy_file .config/Code/User/keybindings.json
copy_dir .config/Code/User/snippets
if command -v code >/dev/null 2>&1; then
  capture_optional "$LISTS/vscode-extensions.txt" bash -c 'code --list-extensions | sort -u'
fi

# Remove transient session sockets/state accidentally included with small config dirs.
rm -rf "$FILES/.config/ibus/bus"
rm -f "$FILES/.config/org.gnome.Ptyxis/session.gvariant"
rm -f "$FILES/.config/tiling-assistant/tiledSessionRestore"*.json

apt-mark showmanual | sort -u > "$LISTS/apt-manual.txt"
dpkg-query -W -f='${binary:Package}\t${Version}\n' | sort -u > "$LISTS/dpkg-all.tsv"
if command -v snap >/dev/null 2>&1; then capture_optional "$LISTS/snaps.txt" bash -c "snap list | tail -n +2 | awk '{print \\\$1}' | sort -u"; fi
if command -v flatpak >/dev/null 2>&1; then capture_optional "$LISTS/flatpaks.txt" bash -c 'flatpak list --app --columns=application | sort -u'; fi
if command -v gnome-extensions >/dev/null 2>&1; then capture_optional "$LISTS/gnome-extensions.txt" bash -c 'gnome-extensions list | sort -u'; fi

# Desktop preferences. Exclude accounts, credentials, recent files and app secrets.
mkdir -p "$ROOT/desktop"
if command -v dconf >/dev/null 2>&1; then
  capture_optional "$ROOT/desktop/gnome.dconf" dconf dump /org/gnome/
  capture_optional "$ROOT/desktop/gtk.dconf" dconf dump /org/gtk/
fi

date --iso-8601=seconds > "$ROOT/LAST_BACKUP"
echo "Backup snapshot updated in $ROOT"

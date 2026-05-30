#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

systemctl --user disable --now gnome-unlock-remap.service 2>/dev/null || true
systemctl --user disable --now gnome-macos-remap.service 2>/dev/null || true

rm -f "$HOME/.config/systemd/user/gnome-unlock-remap.service"
rm -f "$HOME/.local/share/systemd/user/gnome-macos-remap.service"
rm -f "$HOME/.local/bin/gnome-unlock-remap.sh"
rm -f "$HOME/.local/bin/terminal-console-ctrl-d.sh"
rm -rf "$HOME/.config/gnome-macos-remap"

"$repo_dir/scripts/reset-gnome-settings.sh"

systemctl --user daemon-reload

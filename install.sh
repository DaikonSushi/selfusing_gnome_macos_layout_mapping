#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

install -Dm644 "$repo_dir/config/config.yml" "$HOME/.config/gnome-macos-remap/config.yml"
install -Dm644 "$repo_dir/systemd/user/gnome-macos-remap.service" "$HOME/.local/share/systemd/user/gnome-macos-remap.service"
install -Dm644 "$repo_dir/systemd/user/gnome-unlock-remap.service" "$HOME/.config/systemd/user/gnome-unlock-remap.service"
install -Dm755 "$repo_dir/bin/gnome-unlock-remap.sh" "$HOME/.local/bin/gnome-unlock-remap.sh"
install -Dm755 "$repo_dir/bin/terminal-console-ctrl-d.sh" "$HOME/.local/bin/terminal-console-ctrl-d.sh"

"$repo_dir/scripts/apply-gnome-settings.sh"

systemctl --user daemon-reload
systemctl --user enable --now gnome-macos-remap.service
systemctl --user enable --now gnome-unlock-remap.service

if ! command -v xremap >/dev/null 2>&1; then
  cat <<'MSG'
WARN: xremap is not on PATH.
      Install it first, or run: ./scripts/install-xremap-latest.sh
      On Wayland GNOME, also enable the xremap GNOME Shell extension:
      https://extensions.gnome.org/extension/5060/xremap/
MSG
fi

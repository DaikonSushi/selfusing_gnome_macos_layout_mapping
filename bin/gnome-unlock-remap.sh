#!/usr/bin/env bash
set -euo pipefail

dbus-monitor --session "type='signal',interface='org.gnome.ScreenSaver'" |
while IFS= read -r line; do
  if grep -q "boolean false" <<<"$line"; then
    sleep 1
    systemctl --user restart gnome-macos-remap.service
  fi
done

#!/usr/bin/env bash
set -euo pipefail

arch="$(uname -m)"
case "$arch" in
  x86_64|aarch64) ;;
  *)
    echo "Unsupported architecture: $arch" >&2
    exit 1
    ;;
esac

session_type="${XDG_SESSION_TYPE:-wayland}"
case "$session_type" in
  wayland) archive="xremap-linux-${arch}-gnome.zip" ;;
  x11) archive="xremap-linux-${arch}-x11.zip" ;;
  *)
    echo "Unsupported XDG_SESSION_TYPE: $session_type" >&2
    exit 1
    ;;
esac

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

url="https://github.com/xremap/xremap/releases/latest/download/$archive"
cd "$tmp_dir"

if command -v curl >/dev/null 2>&1; then
  curl -fL -o "$archive" "$url"
else
  wget -O "$archive" "$url"
fi

unzip -o "$archive"
sudo install -Dm755 xremap /usr/local/bin/xremap

echo 'KERNEL=="uinput", GROUP="input", TAG+="uaccess"' | sudo tee /etc/udev/rules.d/99-xremap-uinput.rules >/dev/null
echo uinput | sudo tee /etc/modules-load.d/uinput.conf >/dev/null
sudo modprobe uinput || true
sudo gpasswd -a "$USER" input

echo "Installed xremap to /usr/local/bin/xremap."
echo "Log out and back in if this user was newly added to the input group."

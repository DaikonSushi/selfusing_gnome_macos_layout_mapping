# Self-use GNOME macOS Layout Mapping

Portable configuration for using a macOS-like keyboard layout on Fedora GNOME
Wayland. It is based on `xremap` plus user-level systemd services.

## How it works

The core remapping is done by `xremap`.

- `config/config.yml` swaps Ctrl and Command/Windows keys with `modmap`.
- The `keymap` section then translates common macOS-style shortcuts into GNOME,
  Nautilus, Terminal, Console, Ptyxis, and Eclipse shortcuts.
- `systemd/user/gnome-macos-remap.service` starts `xremap --watch=device`, so the
  remapper keeps watching keyboard devices after reconnects.
- `systemd/user/gnome-unlock-remap.service` runs a small D-Bus listener. When
  GNOME emits the ScreenSaver `boolean false` signal after unlock, it restarts
  `gnome-macos-remap.service`. This fixes the common post-unlock state where the
  keyboard device is present but the remap no longer applies.
- `scripts/apply-gnome-settings.sh` changes GNOME/Mutter shortcuts that would
  otherwise capture Command-like combinations before applications see them.

Because the services use `%h` and scripts use `$HOME`, this repository does not
contain machine-specific `/home/<user>` paths.

## Install on a new Fedora GNOME machine

Install common dependencies:

```bash
sudo dnf install git curl unzip xdotool gnome-shell-extension-common
```

Install `xremap` and configure uinput permissions:

```bash
./scripts/install-xremap-latest.sh
```

For GNOME Wayland, install and enable the xremap GNOME Shell extension:

https://extensions.gnome.org/extension/5060/xremap/

Then install this mapping:

```bash
./install.sh
```

Log out and back in after the first install if the script added your user to the
`input` group.

## Uninstall

```bash
./uninstall.sh
```

This disables the two user services, removes the installed user files, and resets
the GNOME settings managed by this repository. It does not remove
`/usr/local/bin/xremap` or the udev/input-group setup.

## Useful commands

```bash
systemctl --user status gnome-macos-remap.service
systemctl --user status gnome-unlock-remap.service
journalctl --user -u gnome-macos-remap.service -u gnome-unlock-remap.service -f
```

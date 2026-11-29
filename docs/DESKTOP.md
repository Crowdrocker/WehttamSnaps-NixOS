# Desktop environment

The host configuration combines multiple selectable desktop sessions and Wayland components. The current SDDM default is Umbriel, while Niri and KDE Plasma are also enabled.

## Session components

| Component | Configuration |
|---|---|
| SDDM | `etc/nixos/modules/desktop-common.nix` |
| Niri | `etc/nixos/modules/desktop-niri.nix` |
| Umbriel | `etc/nixos/modules/desktop-umbriel.nix` |
| iNiR | `etc/nixos/modules/inir.nix` |
| Luciole | `etc/nixos/modules/desktop-common.nix` and flake input |
| KDE Plasma 6 | `etc/nixos/configuration.nix` |
| User desktop files | Top-level dotfile directories such as `niri/` and `umbriel/` |

## Niri

The NixOS module enables Niri and registers its login session:

```nix
programs.niri.enable = true;
```

The repository's Niri user configuration lives under `niri/.config/niri/`. Review the keybinds, outputs, startup commands, and scripts before deploying it to a different machine.

## Umbriel

Umbriel is enabled through `programs.umbriel.enable` and its Cachix binary cache is configured in `desktop-umbriel.nix`.

The flake imports the upstream Umbriel NixOS module. The default login session is currently forced to `umbriel` in `configuration.nix`.

## iNiR

`modules/inir.nix` enables iNiR for the `wehttamsnaps` user. It sets `desktop.enable = false` because the repository separately configures Niri, SDDM, PipeWire, NetworkManager, and Bluetooth.

The module seeds a starter Niri config only when one does not already exist. Review this behavior if you already maintain a custom `~/.config/niri` file.

## KDE Plasma

KDE Plasma 6 is enabled alongside the Wayland sessions. It remains selectable through the display manager; the default is not Plasma.

## Portals and file chooser

`desktop-common.nix` configures XDG Desktop Portal and includes GTK portal support. It sets the Luciole file chooser as the preferred file chooser for common, Niri, and Umbriel portal configurations.

When screen sharing, screenshots, file selection, or app permissions fail, inspect:

```bash
echo "$XDG_CURRENT_DESKTOP"
echo "$WAYLAND_DISPLAY"
systemctl --user status xdg-desktop-portal
systemctl --user status xdg-desktop-portal-gtk
journalctl --user -b -u xdg-desktop-portal
```

Some portal implementations may be session-specific. Do not assume a portal service name exists until you check the installed session packages.

## Wayland utilities

The shared desktop module installs utilities including:
- `wl-clipboard` and `cliphist` for clipboard workflows.
- `grim` and `slurp` for screenshots and region selection.
- `xwayland-satellite` for X11 compatibility.
- `quickshell` for shell components.
- Rofi, OpenRGB, GOverlay, and other desktop tools.

## Dotfile deployment

The repository contains configuration directories such as `niri/`, `umbriel/`, `rofi/`, and `ghostty/`. Their presence does not mean `install.sh` automatically copies them into the user's home directory. See [Dotfiles](DOTFILES.md) before syncing them.

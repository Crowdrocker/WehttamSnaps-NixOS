# Configuration map

Use this map to find the file responsible for a feature.

## NixOS system

| Feature | File |
|---|---|
| Flake inputs and `Snapspc` host output | `etc/nixos/flake.nix` |
| Main imports, timezone, locale, kernel, Plasma, default session, stateVersion | `etc/nixos/configuration.nix` |
| User, bootloader, NetworkManager, base tools, Nix settings | `etc/nixos/modules/base.nix` |
| PipeWire and Bluetooth | `etc/nixos/modules/audio.nix` |
| Creative applications and media tools | `etc/nixos/modules/creative-apps.nix` |
| SDDM, portals, fonts, shared Wayland utilities | `etc/nixos/modules/desktop-common.nix` |
| Niri enablement | `etc/nixos/modules/desktop-niri.nix` |
| Umbriel and Cachix settings | `etc/nixos/modules/desktop-umbriel.nix` |
| Filesystem mounts | `etc/nixos/modules/filesystems.nix` |
| Flatpak and Flathub | `etc/nixos/modules/flatpak.nix` |
| AMD graphics, Steam, GameMode, launchers | `etc/nixos/modules/gaming.nix` |
| iNiR integration | `etc/nixos/modules/inir.nix` |
| Sound-system script package | `etc/nixos/modules/sound-system.nix` |
| Ollama service | `etc/nixos/modules/ollama.nix` |
| Tauri development shell | `etc/nixos/modules/Tauri.nix` |

## User configuration

| Feature | Repository path |
|---|---|
| Niri | `niri/.config/niri/` |
| Umbriel | `umbriel/.config/umbriel/` |
| Fastfetch | `fastfetch/.config/fastfetch/` |
| Ghostty | `ghostty/.config/ghostty/` |
| GOverlay | `goverlay/.config/goverlay/` |
| Rofi | `rofi/.config/rofi/` |
| Starship | `starship/.config/starship/` |
| WehttamSnaps app settings | `wehttamsnaps/.config/wehttamsnaps/` |

## Deployment

| Task | Mechanism |
|---|---|
| Deploy NixOS configuration | `./install.sh` |
| Preview NixOS deployment | `./install.sh --dry-run` |
| Copy without activating | `./install.sh --no-rebuild` |
| Apply NixOS manually | `nixos-rebuild switch --flake ...#Snapspc` |
| Deploy home dotfiles | Separate, reviewed process; not performed by `install.sh` |

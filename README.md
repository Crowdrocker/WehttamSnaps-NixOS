# WehttamSnaps-NixOS

Personal NixOS configuration and desktop setup for the `Snapspc` host, including Niri, Umbriel, gaming, creative tools, and workstation dotfiles.

> **Important:** This repository contains host-specific settings. Review the hardware, user account, filesystems, GPU acceleration, and enabled services before applying it. It is not a generic NixOS installer.

## Automated NixOS configuration installer

Clone the repository and inspect the configuration before running the interactive installer:

```sh
git clone https://github.com/Crowdrocker/WehttamSnaps-NixOS.git
cd WehttamSnaps-NixOS
less etc/nixos/configuration.nix
less etc/nixos/flake.nix
./install.sh --dry-run
./install.sh
```

The installer runs as your normal user and requests `sudo` only for privileged operations. It:

- Copies `etc/nixos/` into `/etc/nixos/` (or a destination you specify).
- Preserves the target machine's existing `hardware-configuration.nix`, generating one if absent.
- Makes a timestamped backup of an existing destination before copying.
- Does not delete unrelated files from the destination.
- Asks separately before copying and before activating the system with `nixos-rebuild switch`.

Useful options:

```sh
./install.sh --dry-run
./install.sh --no-rebuild
./install.sh --host Snapspc --destination /etc/nixos
./install.sh --help
```

For details, safety notes, manual recovery, and WS Control Center steps, see [docs/INSTALL.md](docs/INSTALL.md).

## WS Control Center on NixOS

This configuration includes a development shell for [WS Control Center](https://github.com/Crowdrocker/WS-Control-Center), a Linux-focused Tauri v2 desktop app for game libraries, Mod Organizer 2/Proton diagnostics, local Ollama, OBS, dotfile backup, and system tools.

- [WS Control Center on NixOS: setup, development, and troubleshooting](docs/WS-CONTROL-CENTER.md)
- NixOS Tauri development shell: [`etc/nixos/modules/Tauri.nix`](etc/nixos/modules/Tauri.nix)
- Ollama system service: [`etc/nixos/modules/ollama.nix`](etc/nixos/modules/ollama.nix)
- Upstream application source: [Crowdrocker/WS-Control-Center](https://github.com/Crowdrocker/WS-Control-Center)

The app source remains in its own repository; the NixOS repo supplies the development environment and system-level Ollama service. Follow the guide to clone the app and use it with this configuration.

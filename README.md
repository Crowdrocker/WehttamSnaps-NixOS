# WehttamSnaps-NixOS

Personal NixOS configuration and desktop setup for the `Snapspc` host, including Niri, Umbriel, gaming, creative tools, and workstation dotfiles.

## WS Control Center on NixOS

This configuration includes a development shell for [WS Control Center](https://github.com/Crowdrocker/WS-Control-Center), a Linux-focused Tauri v2 desktop app for game libraries, Mod Organizer 2/Proton diagnostics, local Ollama, OBS, dotfile backup, and system tools.

- [WS Control Center on NixOS: setup, development, and troubleshooting](docs/WS-CONTROL-CENTER.md)
- NixOS Tauri development shell: [`etc/nixos/modules/Tauri.nix`](etc/nixos/modules/Tauri.nix)
- Ollama system service: [`etc/nixos/modules/ollama.nix`](etc/nixos/modules/ollama.nix)
- Upstream application source: [Crowdrocker/WS-Control-Center](https://github.com/Crowdrocker/WS-Control-Center)

The app source remains in its own repository; the NixOS repo supplies the development environment and system-level Ollama service. Follow the guide to clone the app and use it with this configuration.

## Applying the NixOS configuration

Review the host-specific configuration and hardware settings before applying them. From a checkout that contains `etc/nixos/flake.nix`, rebuild with:

```sh
sudo nixos-rebuild switch --flake ./etc/nixos#Snapspc
```

This repository is a personal configuration, not a generic installer. Do not apply it to another machine without reviewing hardware, users, services, and disk settings first.

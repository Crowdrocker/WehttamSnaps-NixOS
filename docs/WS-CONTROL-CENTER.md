# WS Control Center on NixOS

This guide connects the WS Control Center desktop app to the `WehttamSnaps-NixOS` configuration. The application source is maintained separately at [Crowdrocker/WS-Control-Center](https://github.com/Crowdrocker/WS-Control-Center); this repository provides the Tauri development shell and can run the app's optional Ollama backend as a NixOS service.

## What this integration provides

- A Nix development shell with Rust/Cargo, Node.js, Tauri's Linux build libraries, and the `xz` library needed by the Tauri CLI's native Node binding.
- An optional Ollama system service configured in [`../etc/nixos/modules/ollama.nix`](../etc/nixos/modules/ollama.nix).
- A documented source checkout/build workflow for the upstream Tauri application.

This does **not** vendor or automatically install the application source into the NixOS repository. Keeping the app in its own repository lets it be cloned, updated, and developed independently.

## Requirements and compatibility

- NixOS with flakes enabled for applying the system configuration. `nix-shell` can also evaluate the existing shell file in legacy mode.
- A graphical Linux session (Wayland or X11) and the system libraries supplied by `etc/nixos/modules/Tauri.nix`.
- Network access for cloning the source and fetching Rust/Node dependencies on the first build.

WS Control Center is a Linux-focused Tauri v2 application. Its README identifies Arch Linux as the primary target; other Linux distributions may work. NixOS has been used to build and launch the app with this repository's shell. Some app guidance—especially Mod Organizer 2 setup—is Arch-specific and should be treated as diagnostic notes rather than NixOS installation instructions.

## 1. Apply or verify the NixOS configuration

The flake's host is named `Snapspc`. From the root of this repository, inspect the configuration and apply it with:

```sh
sudo nixos-rebuild switch --flake ./etc/nixos#Snapspc

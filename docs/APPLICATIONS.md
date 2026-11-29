# Applications and workstation software

This guide summarizes application groups declared in the current NixOS modules.

## Creative and media applications

`modules/creative-apps.nix` enables Firefox and GPU Screen Recorder and installs a collection that includes:
- Darktable, RawTherapee, GIMP, Krita, Inkscape, Blender, and Kdenlive.
- ImageMagick, FFmpeg, VLC, wf-recorder, and MPV.
- Thunderbird, Signal Desktop, qBittorrent, Nautilus, yt-dlp, and translate-shell.
- Tesseract with several language packs.

Check the NixOS option and package attribute names against the current nixpkgs revision if evaluation fails.

## Desktop utilities

`modules/desktop-common.nix` provides shared Wayland and desktop components, including clipboard tools, screenshots, XWayland compatibility, Quickshell, Rofi, OpenRGB, GOverlay, and UpScayl.

## Flatpak

`modules/flatpak.nix` enables Flatpak and installs some desktop applications natively from nixpkgs. It also defines a one-shot service to add Flathub if it is not already configured.

Check configured remotes and installed apps:

```bash
flatpak remotes
flatpak list
```

Install an additional Flatpak:

```bash
flatpak install flathub APP_ID
```

Replace `APP_ID` with the actual application ID.

## Sound system utility

`modules/sound-system.nix` packages the repository's `etc/nixos/assets/sound-system` script and sound assets, exposing `sound-system` and `jarvis` commands. It also creates compatibility symlinks under `/usr/bin`.

Inspect the source under `etc/nixos/assets/sound-system` before changing its behavior.

## Ollama

The current `modules/ollama.nix` enables Ollama with `pkgs.ollama-rocm`, intended for supported AMD hardware.

Check the service:

```bash
systemctl status ollama
```

Check the local API:

```bash
curl http://127.0.0.1:11434/api/tags
```

Model downloads consume disk space and memory. Confirm ROCm support for the exact GPU and nixpkgs revision before assuming GPU acceleration is active.

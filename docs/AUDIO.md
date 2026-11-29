# Audio

The system uses PipeWire with ALSA and PulseAudio compatibility enabled.

## NixOS configuration

`etc/nixos/modules/audio.nix` enables:
- PipeWire.
- ALSA support, including 32-bit ALSA.
- PulseAudio compatibility.
- Bluetooth and power-on at boot.
- Blueman.
- `pavucontrol`, `qpwgraph`, Helvum, QjackCtl, and EasyEffects.

## Check audio services

```bash
systemctl --user status pipewire
systemctl --user status wireplumber
wpctl status
pactl info
```

If a service name is not present on your system, inspect the available user units:

```bash
systemctl --user list-units | grep -E 'pipewire|wireplumber'
```

## Graphical routing

- `pavucontrol` is useful for selecting application input/output devices.
- `qpwgraph` and Helvum show PipeWire nodes and connections.
- EasyEffects provides user-facing processing for microphone and playback streams.

Avoid routing the same output into OBS twice. For example, capturing both a full desktop monitor and a separate application capture for the same game can cause doubled audio.

## Bluetooth

Bluetooth and Blueman are enabled by `audio.nix`. Check:

```bash
bluetoothctl show
bluetoothctl devices
```

## OBS and streaming

OBS application capture and plugin availability depend on the OBS package and plugins installed on the machine. This repository's current NixOS modules do not declare a complete OBS streaming profile or OBS-specific PipeWire capture plugin.

For separate game, Discord, desktop, and microphone channels:
1. Use PipeWire-aware application capture sources where available.
2. Disable duplicate global desktop audio capture if using separate application sources.
3. Route and monitor sources using `qpwgraph` or `pavucontrol`.
4. Test each source independently before going live.
5. Keep a full stream mix on the streaming track and isolate sources on additional recording tracks if required.

## Microphone processing

A practical OBS starting chain is:
1. Noise suppression (RNNoise if available).
2. Expander or noise gate, adjusted to the room and microphone.
3. Equalizer or high-pass filter if needed.
4. Compressor.
5. Limiter.

These are starting points, not universal settings. Listen to recordings and adjust thresholds to avoid cutting off speech or amplifying room noise. Linux OBS filter/plugin availability can vary by package build.

## Troubleshooting

- Confirm the correct input is selected in the desktop audio settings.
- Check application volume and routing in `pavucontrol`.
- Inspect nodes in `qpwgraph`.
- Restart user audio services only after collecting diagnostic output.
- Check `journalctl --user -b` for PipeWire or WirePlumber errors.

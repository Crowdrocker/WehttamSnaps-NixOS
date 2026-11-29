# Troubleshooting

Start with the exact error message and identify whether the problem is evaluation, build, activation, boot, desktop session, hardware, or application-specific.

## General system information

```bash
nixos-version
uname -a
nix flake show ./etc/nixos
```

## Flake evaluation fails

```bash
nix flake check ./etc/nixos
sudo nixos-rebuild build --flake ./etc/nixos#Snapspc
```

Read the first meaningful error in the output. Common causes include an invalid option, renamed package attribute, incompatible upstream module, or stale flake lock.

Do not immediately delete `flake.lock`; it pins the inputs used by the system.

## Rebuild fails after configuration copy

The installer creates a timestamped backup but does not automatically restore it after a failed rebuild. See [Installation: Backup and recovery](INSTALL.md#backup-and-recovery).

Use a known-good boot generation if the new generation cannot boot.

## Display manager or session does not start

Check SDDM:

```bash
systemctl status display-manager
journalctl -b -u display-manager
```

Inspect available session files:

```bash
find /run/current-system/sw/share/wayland-sessions \
     /run/current-system/sw/share/xsessions \
     -maxdepth 1 -type f 2>/dev/null
```

The configured default session is Umbriel. Niri and KDE Plasma are also enabled in the current configuration.

## Wayland portals or screen sharing fail

```bash
echo "$XDG_CURRENT_DESKTOP"
echo "$WAYLAND_DISPLAY"
systemctl --user status xdg-desktop-portal
journalctl --user -b -u xdg-desktop-portal
```

Portal backends can vary by session. Check installed portal packages and session-specific configuration before changing defaults.

## Audio device missing

```bash
wpctl status
pactl info
systemctl --user status pipewire
systemctl --user status wireplumber
```

Use `pavucontrol` to inspect device profiles and application streams. Use `qpwgraph` or Helvum to inspect routing.

## GPU or Vulkan issue

```bash
lspci -nnk | grep -A3 -E 'VGA|3D|Display'
ls -l /dev/dri
vulkaninfo --summary
glxinfo -B
```

Review the RX 7600-specific environment variables in `modules/gaming.nix`. Those selectors are not generic AMD settings.

## Storage mount missing

```bash
lsblk -f
findmnt
journalctl -b | grep -i mount
```

Compare the actual UUID and filesystem with `modules/filesystems.nix`. Do not format a drive to fix a mount error.

## Ollama is unavailable

```bash
systemctl status ollama
curl http://127.0.0.1:11434/api/tags
```

Confirm that the service is enabled and that a model has been downloaded. ROCm acceleration depends on the selected package, GPU support, and current driver stack.

## Capture diagnostics before asking for help

Include:
- The command you ran.
- The complete first error block.
- `nixos-version`.
- The relevant Nix file and module.
- Whether the issue began after a flake update, module change, or system rebuild.

Remove private paths, tokens, and other sensitive information before posting logs publicly.

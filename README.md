# WehttamSnaps-NixOS

Personal NixOS workstation configuration and desktop setup for the **Snapspc** host.

This repository brings together a flake-based NixOS system configuration, Niri and Umbriel desktop sessions, gaming and creative software, PipeWire audio, AMD graphics support, workstation utilities, and selected dotfiles.

> [!WARNING]
> This is a host-specific configuration, not a generic NixOS installer. Before applying it to another computer, review the bootloader, user account, storage UUIDs, graphics settings, services, and hardware configuration.

## Documentation

| Guide | Description |
|---|---|
| [Installation](docs/INSTALL.md) | Deploy the configuration safely to an existing NixOS installation |
| [System maintenance](docs/SYSTEM.md) | Flakes, rebuilds, generations, updates, and garbage collection |
| [Desktop environment](docs/DESKTOP.md) | Niri, Umbriel, iNiR, SDDM, portals, and Wayland |
| [Hardware and graphics](docs/HARDWARE.md) | AMD graphics, GPU selection, monitors, and hardware checks |
| [Gaming](docs/GAMING.md) | Steam, Proton, GameMode, MangoHud, Vulkan, and launchers |
| [Audio](docs/AUDIO.md) | PipeWire, Bluetooth, routing, and troubleshooting |
| [Storage](docs/STORAGE.md) | Host-specific mount points and safe filesystem changes |
| [Applications](docs/APPLICATIONS.md) | Creative, desktop, Flatpak, and workstation applications |
| [Dotfiles](docs/DOTFILES.md) | Repository layout and configuration ownership |
| [Development](docs/DEVELOPMENT.md) | Development tools and optional WS Control Center integration |
| [WS Control Center add-on](docs/WS-CONTROL-CENTER.md) | Optional companion app: features, setup, NixOS build notes, and safety boundaries |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Diagnostics and recovery procedures |
| [Configuration map](docs/CONFIGURATION-MAP.md) | Where each feature is configured |
| [Repository audit notes](docs/AUDIT-NOTES.md) | Items to verify in the current source before the next rebuild |
| [Changelog](docs/CHANGELOG.md) | Documentation and configuration change notes |

## Quick start

Clone the repository and inspect the host configuration before making changes:

```bash
git clone https://github.com/Crowdrocker/WehttamSnaps-NixOS.git
cd WehttamSnaps-NixOS

less etc/nixos/flake.nix
less etc/nixos/configuration.nix
less etc/nixos/modules/filesystems.nix

./install.sh --help
./install.sh --dry-run
```

If the target is the intended `Snapspc` machine and the dry run looks correct:

```bash
./install.sh
```

The installer asks before copying files and asks separately before running `nixos-rebuild switch`. Read [Installation](docs/INSTALL.md) before proceeding.

## What the installer does

`install.sh` is a configuration deployment helper for an **already-installed NixOS system**. It does not partition disks or install NixOS from an ISO.

- Copies `etc/nixos/` to `/etc/nixos/` (or a chosen destination).
- Preserves the destination machine's `hardware-configuration.nix`.
- Creates a timestamped backup of an existing destination.
- Does not delete unrelated destination files.
- Requests confirmation before copying and before activating the configuration.
- Supports `--dry-run` and `--no-rebuild`.

## Repository structure

```text
WehttamSnaps-NixOS/
├── docs/                    # Project documentation
├── etc/nixos/
│   ├── flake.nix            # Flake inputs and Snapspc host output
│   ├── configuration.nix    # Main system configuration and imports
│   └── modules/             # Reusable feature modules
├── niri/.config/niri/       # Niri configuration
├── umbriel/.config/umbriel/ # Umbriel configuration
├── fastfetch/               # Fastfetch configuration
├── ghostty/                 # Ghostty configuration
├── goverlay/                # GOverlay configuration
├── rofi/                    # Rofi configuration
├── starship/                # Starship configuration
├── wehttamsnaps/            # Project-specific user configuration
├── usr/                     # Supporting system-level files
└── install.sh               # Interactive NixOS configuration deployer
```

The exact set of files can evolve. Use the repository tree as the source of truth.

## Host profile

The current flake exports `nixosConfigurations.Snapspc` for `x86_64-linux`. The configuration sets the hostname through `hostName`, uses the `wehttamsnaps` account, defaults the display manager to the Umbriel session, and includes Niri and KDE Plasma as selectable desktop sessions.

The current configuration also includes:
- Nixpkgs `nixos-unstable`.
- Umbriel, iNiR, and Luciole flake inputs.
- NetworkManager and systemd-boot.
- PipeWire, Bluetooth, and audio utilities.
- AMD graphics and gaming support.
- Steam, GameMode, MangoHud, and game launchers.
- Creative applications and Flatpak support.
- An Ollama service configured with the ROCm package.
- A Tauri development shell for WS Control Center.

See the individual guides and Nix files before changing any of these components.

## Important safety notes

1. Never copy another computer's `hardware-configuration.nix` onto this host.
2. Review every UUID and mount point in `etc/nixos/modules/filesystems.nix`.
3. Keep a known-good NixOS generation available before changing boot or graphics settings.
4. Do not publish passwords, API tokens, private keys, or personal credentials in this repository.
5. Keep the flake lockfile under version control; update inputs deliberately.
6. Test changes with `nix flake check` and a build before activating where practical.

## Related projects

- [WS Control Center](https://github.com/Crowdrocker/WS-Control-Center) — companion Tauri desktop application.
- [Niri](https://github.com/niri-wm/niri)
- [Umbriel](https://github.com/noctalia-dev/umbriel)
- [iNiR](https://github.com/snowarch/inir)
- [Luciole](https://github.com/noctalia-dev/luciole)

## License

See [LICENSE](LICENSE). The repository currently declares GPL-3.0.

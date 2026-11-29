# Dotfiles and repository layout

This repository contains both NixOS system configuration and user-level application configuration. They have different deployment lifecycles.

## Main areas

| Path | Purpose |
|---|---|
| `etc/nixos/` | NixOS flake, main configuration, and modules |
| `niri/.config/niri/` | Niri compositor configuration and related scripts |
| `umbriel/.config/umbriel/` | Umbriel user configuration |
| `fastfetch/` | Fastfetch configuration |
| `ghostty/` | Ghostty terminal configuration |
| `goverlay/` | GOverlay configuration |
| `rofi/` | Rofi configuration |
| `starship/` | Starship prompt configuration |
| `wehttamsnaps/` | Project-specific user configuration |
| `usr/` | Supporting system-level files |

The exact contents can change; inspect the tree before deploying.

## Important distinction

`install.sh` deploys only the NixOS configuration in `etc/nixos/`. It does not automatically copy the other top-level directories into `$HOME`.

This separation is intentional: system modules are activated by NixOS, while user dotfiles require a separate deployment strategy.

## Safe manual inspection

```bash
find niri umbriel fastfetch ghostty rofi starship wehttamsnaps -maxdepth 5 -type f
```

Review configuration files before linking or copying them over existing files.

## Stow

GNU Stow is installed by the base module and can be used to manage home-directory symlinks. Only use it after confirming that each package directory has the expected Stow layout. Do not blindly run `stow */` from the repository root: many folders contain nested `.config` paths and may not be independent Stow packages.

## Keep generated files out of Git

Avoid committing:
- Build outputs and caches.
- Personal credentials, tokens, or private keys.
- Machine-generated hardware configuration from unrelated systems.
- Runtime state and logs.
- Private application databases.

Use `.gitignore` for generated files, but do not ignore source configuration or lockfiles that are required to reproduce the system.

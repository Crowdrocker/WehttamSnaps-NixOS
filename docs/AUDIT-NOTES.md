# Repository audit notes

These notes record observations from reviewing the repository's current `main` branch on 2026-11-28. They are documentation findings, not automatic changes. Review and test each item before editing the configuration.

## 1. `hardware-configuration.nix` appears twice in `configuration.nix`

The current import list includes `./hardware-configuration.nix` near the beginning and again later in the list. NixOS module imports are commonly composed as a list, but the duplicate is redundant and should be cleaned up when the configuration is next edited.

## 2. Ollama module is included twice

The flake output includes `./modules/ollama.nix` in its module list, while `configuration.nix` also imports `./modules/ollama.nix`. Choose one import location to avoid duplicate module inclusion and keep the structure clear.

## 3. Review the Blender package expression

The current `creative-apps.nix` source contains `pkgsRocm.blender` in the package list. Confirm that `pkgsRocm` is defined in the actual file before rebuilding. If it is not defined, the expression is likely an evaluation error; the intended package may be `blender-hip` or `blender` depending on the selected nixpkgs package set and desired GPU backend. Do not substitute a package without checking the current nixpkgs revision.

## 4. Filesystem mounts are host-specific

`modules/filesystems.nix` contains UUID-based mounts for several named volumes. Verify every UUID against `lsblk -f` on the target machine. Never assume those identifiers match another installation.

## 5. RX 7600 selection overrides are hardware-specific

`modules/gaming.nix` sets environment variables that target a device named RX 7600 and a specific PCI ID. These should be reviewed if the host GPU changes or if the integrated GPU should be used for desktop rendering.

## 6. `system.stateVersion`

The current system state version is `26.05`. Treat it as a compatibility setting, not as a package release selector. Do not update it merely because a newer NixOS release is available.

## Verification checklist

Before activating changes that address these notes:

```bash
nix flake check ./etc/nixos
sudo nixos-rebuild build --flake ./etc/nixos#Snapspc
```

Then inspect the build output and only activate after the evaluation and build complete successfully.

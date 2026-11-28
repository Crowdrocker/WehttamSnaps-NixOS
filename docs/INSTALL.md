# Installing WehttamSnaps-NixOS

This installer deploys the repository's NixOS configuration to a running NixOS machine. It is deliberately interactive and preserves the machine-generated hardware configuration. It does **not** install NixOS onto a blank disk, partition drives, or automatically stow every repository directory into your home folder.

## Before you start

1. Run this only on a NixOS system with `sudo`, `rsync`, `nixos-rebuild`, and Nix available.
2. Clone this repository and inspect `etc/nixos/flake.nix`, `etc/nixos/configuration.nix`, and the modules they import.
3. Confirm that the target machine is compatible. The current flake defines the `Snapspc` host and the configuration has host-specific user, boot, GPU, and system settings.
4. Keep a backup of important data. The script backs up `/etc/nixos`, but it does not back up personal files or guarantee recovery from a misconfigured system.

## Preview and install

```sh
git clone https://github.com/Crowdrocker/WehttamSnaps-NixOS.git
cd WehttamSnaps-NixOS
./install.sh --dry-run
./install.sh
```

The dry run prints the proposed synchronization and does not change files or rebuild. For an alternate flake host or destination:

```sh
./install.sh --host Snapspc --destination /etc/nixos
```

To copy the configuration but decide about activation later:

```sh
./install.sh --no-rebuild
```

The installer copies the contents of `etc/nixos/` to the destination without deleting unrelated destination files. It excludes the repository's `hardware-configuration.nix` and `.git` metadata. If the destination already has a hardware configuration, it remains untouched. If none exists, the installer asks NixOS to generate one for the local machine after copying the configuration.

Before the copy, the script asks for confirmation and creates a timestamped backup directory such as `/etc/nixos.backup.20261128-120000`. It asks separately before running `nixos-rebuild switch`, which builds and activates the chosen flake host. Read the output and do not proceed if it proposes unexpected settings.

## Manual activation

After reviewing the files, apply them manually with:

```sh
sudo nixos-rebuild switch --flake /etc/nixos#Snapspc \
  --option experimental-features "nix-command flakes"
```

If you selected a custom destination or host, replace `/etc/nixos` and `Snapspc` accordingly.

## If the rebuild fails

The installer does not automatically roll back the file copy if Nix evaluation or activation fails; the timestamped backup remains available. To restore the saved config (replace the timestamp with the actual backup directory):

```sh
sudo mv /etc/nixos /etc/nixos.failed
sudo cp -a /etc/nixos.backup.TIMESTAMP /etc/nixos
```

Then use a known-good generation from the boot menu or run `sudo nixos-rebuild switch --rollback` where appropriate. Avoid deleting the backup until the system has booted successfully and the new generation is verified.

## What the installer does not do

- It does not partition or format disks and is not an ISO/first-boot installer.
- It does not overwrite your generated hardware configuration.
- It does not remove extra files from `/etc/nixos`.
- It does not stow dotfiles or move existing home-directory files.
- It does not automatically install the WS Control Center application binary. To build and run the app from source on NixOS, follow [WS Control Center on NixOS](WS-CONTROL-CENTER.md).

## Troubleshooting

### `rsync` is missing

Install it temporarily with Nix, then rerun the script:

```sh
nix shell nixpkgs#rsync
```

### Flake input evaluation or download fails

Check network access, verify flake support, and retry. The rebuild command enables `nix-command` and `flakes` for that invocation. Do not edit the lockfile unless you intend to update flake inputs.

### Host does not exist

Run `./install.sh --help` and inspect `etc/nixos/flake.nix`. The `--host` value must match a name under `nixosConfigurations` in that file.

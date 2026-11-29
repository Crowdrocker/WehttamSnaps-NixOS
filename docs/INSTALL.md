# Installing WehttamSnaps-NixOS

This guide deploys the repository's NixOS configuration to an **already-installed NixOS machine**. It is not an ISO installer and does not partition or format disks.

## Before you start

- Confirm that the target is NixOS and that you have working `sudo` access.
- Ensure `nix`, `nixos-rebuild`, `rsync`, and `sudo` are available.
- Back up important personal data separately. The installer only backs up the NixOS configuration destination.
- Inspect `etc/nixos/flake.nix`, `etc/nixos/configuration.nix`, all imported modules, and especially `modules/filesystems.nix`.
- Confirm that the target hardware and storage layout match the `Snapspc` configuration, or adapt it first.

## Clone and inspect

```bash
git clone https://github.com/Crowdrocker/WehttamSnaps-NixOS.git
cd WehttamSnaps-NixOS

less etc/nixos/flake.nix
less etc/nixos/configuration.nix
less etc/nixos/modules/filesystems.nix
./install.sh --help
```

## Dry run first

```bash
./install.sh --dry-run
```

The dry run prints the proposed synchronization. It does not copy files or run a rebuild.

## Install interactively

```bash
./install.sh
```

Run this as your normal user, **not** with `sudo`. The script invokes `sudo` only for privileged operations.

The script:
1. Checks that it is running on NixOS.
2. Checks the required commands and selected flake host.
3. Shows the source, destination, and host name.
4. Requests confirmation before copying.
5. Creates a timestamped backup if the destination already exists.
6. Synchronizes `etc/nixos/` while excluding the destination `hardware-configuration.nix` and `.git`.
7. Generates a local hardware configuration only if the destination does not already have one.
8. Requests separate confirmation before running `nixos-rebuild switch`.

The sync does not use `--delete`; unrelated files already in the destination are not removed.

## Installer options

```bash
./install.sh --dry-run
./install.sh --no-rebuild
./install.sh --host Snapspc --destination /etc/nixos
./install.sh --help
```

- `--dry-run`: preview the sync without changing files.
- `--no-rebuild`: copy the configuration but leave activation for later.
- `--host NAME`: select a host declared under `nixosConfigurations` in the flake.
- `--destination PATH`: choose where the NixOS configuration is copied.
- `--help`: print usage.

## Apply manually

If you used `--no-rebuild`, inspect the copied files and activate manually:

```bash
sudo nixos-rebuild switch --flake /etc/nixos#Snapspc \
  --option experimental-features "nix-command flakes"
```

Replace `/etc/nixos` and `Snapspc` if you selected a different destination or host.

You can also build without switching first:

```bash
sudo nixos-rebuild build --flake /etc/nixos#Snapspc \
  --option experimental-features "nix-command flakes"
```

## Backup and recovery

The installer creates a backup beside the destination, for example:

```text
/etc/nixos.backup.20261128-120000
```

If the new configuration fails to evaluate or activate, the backup remains available. The installer does not automatically roll back the copied files.

To restore a backup, replace the timestamp with the actual directory name:

```bash
sudo mv /etc/nixos /etc/nixos.failed
sudo cp -a /etc/nixos.backup.TIMESTAMP /etc/nixos
```

Then boot a known-good generation from the boot menu, or use a rollback when appropriate:

```bash
sudo nixos-rebuild switch --rollback
```

Do not delete the backup until the machine has booted successfully and the new generation has been verified.

## What this installer does not do

- Install NixOS onto a blank disk.
- Partition, format, encrypt, or resize drives.
- Replace the destination machine's generated `hardware-configuration.nix`.
- Remove unrelated files from the destination.
- Automatically deploy every user dotfile into `$HOME`.
- Install the WS Control Center application binary.

For WS Control Center, see [WS Control Center on NixOS](WS-CONTROL-CENTER.md).

## Common errors

### `rsync` is missing

Temporarily provide it with Nix:

```bash
nix shell nixpkgs#rsync
```

Then rerun the installer.

### The host does not exist

Check the output name in `etc/nixos/flake.nix`. The current declared host is `Snapspc`.

### The flake cannot download inputs

Check network connectivity and retry. Avoid deleting or regenerating `flake.lock` as a first troubleshooting step.

### The rebuild fails

Read the first evaluation or build error carefully. Check the backup and use a known-good boot generation if needed. See [Troubleshooting](TROUBLESHOOTING.md).

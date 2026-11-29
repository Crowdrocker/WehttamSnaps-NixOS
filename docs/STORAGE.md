# Storage and filesystem mounts

Storage is one of the most host-specific parts of this configuration.

The current `etc/nixos/modules/filesystems.nix` declares mounts under `/mnt`, including:
- `LINUXDRIVE`
- `GAMEDRIVE`
- `EXTRA1TB`
- `512GB`
- `WettamSnapsMain`

The module uses filesystem UUIDs and mixes ext4 and NTFS mounts. The NTFS mounts use `ntfs-3g` with a configured user and group ID.

> [!CAUTION]
> Do not copy this module to another machine without replacing and verifying every UUID, filesystem type, mount point, and ownership option. A wrong UUID can cause a mount failure or mount the wrong volume.

## Identify drives

```bash
lsblk -f
blkid
findmnt
```

Compare the UUIDs and filesystem types with `modules/filesystems.nix`.

## Test a mount

After rebuilding:

```bash
findmnt /mnt/GAMEDRIVE
df -hT /mnt/GAMEDRIVE
```

Replace the mount point with the one you are checking.

## `nofail`

The current mount options include `nofail`, which allows boot to continue if an optional data volume is unavailable. This is useful for removable or secondary drives, but it does not mean the mount succeeded. Always verify with `findmnt`.

## Changing a drive

1. Back up `modules/filesystems.nix`.
2. Identify the new filesystem UUID with `lsblk -f` or `blkid`.
3. Confirm the filesystem type.
4. Update only the relevant mount entry.
5. Build the configuration before switching.
6. Verify the mount after reboot or activation.

Never format a volume as part of troubleshooting until its contents and backup status are confirmed.

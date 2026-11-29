# System configuration and maintenance

## Flake overview

The entry point is `etc/nixos/flake.nix`.

The current flake:
- Uses `github:NixOS/nixpkgs/nixos-unstable`.
- Imports the Umbriel, iNiR, and Luciole flakes.
- Exports `nixosConfigurations.Snapspc`.
- Targets `x86_64-linux`.
- Passes `userName = "wehttamsnaps"` and `hostName = "Snapspc"` as special arguments.
- Imports `configuration.nix`, `modules/ollama.nix`, and the desktop flake modules.

Review upstream inputs before updating them. Flake input updates can change package versions and module behavior.

## Validate before activation

From the repository root:

```bash
nix flake metadata ./etc/nixos
nix flake check ./etc/nixos
sudo nixos-rebuild build --flake ./etc/nixos#Snapspc
```

If a check is not defined by the flake or an evaluation fails, inspect the exact error before proceeding. A successful build does not guarantee every peripheral or graphical feature works at runtime.

## Apply configuration

From the repository root:

```bash
sudo nixos-rebuild switch --flake ./etc/nixos#Snapspc
```

If the configuration is installed under `/etc/nixos`:

```bash
sudo nixos-rebuild switch --flake /etc/nixos#Snapspc
```

The repository's installer passes the experimental feature flags explicitly. The system module also enables `nix-command` and `flakes`.

## Update flake inputs deliberately

Review current inputs:

```bash
nix flake metadata ./etc/nixos
```

Update all inputs:

```bash
nix flake update ./etc/nixos
```

Or update one input:

```bash
nix flake lock --update-input nixpkgs ./etc/nixos
```

Then inspect the changed lockfile and rebuild:

```bash
git diff -- etc/nixos/flake.lock
sudo nixos-rebuild build --flake ./etc/nixos#Snapspc
```

Commit a tested `flake.lock` so the configuration remains reproducible.

## Generations and rollback

List generations:

```bash
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system
```

Switch to the previous generation:

```bash
sudo nixos-rebuild switch --rollback
```

The boot menu normally retains previous system generations unless cleanup has removed them.

## Garbage collection

The current `configuration.nix` enables automatic weekly garbage collection with `--delete-older-than 7d`.

Manual cleanup can be run with:

```bash
sudo nix-collect-garbage -d
```

This removes old generations and store paths that are no longer reachable. Do not run it while you still need an older generation for recovery.

## Useful commands

```bash
# Current system generation
nixos-version

# Show system profile generations
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system

# Inspect flake outputs
nix flake show ./etc/nixos

# Check a Nix expression
nix-instantiate --parse etc/nixos/configuration.nix

# Rebuild and activate
sudo nixos-rebuild switch --flake ./etc/nixos#Snapspc

# Rebuild and activate, then reboot into new kernel
sudo nixos-rebuild boot --flake ./etc/nixos#Snapspc
```

## Configuration values worth checking

- `system.stateVersion` is currently `26.05`. Do not change this simply to follow a newer release; it controls compatibility defaults.
- `time.timeZone` is `America/Chicago`.
- `services.displayManager.defaultSession` currently selects `umbriel`.
- The flake currently tracks `nixos-unstable`, so package and module changes can arrive frequently.

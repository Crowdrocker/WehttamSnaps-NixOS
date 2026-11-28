#!/usr/bin/env bash
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
NIXOS_SOURCE="$REPO_DIR/etc/nixos"
NIXOS_DEST="/etc/nixos"
HOST_NAME="Snapspc"
DRY_RUN=0
NO_REBUILD=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Safely copy this repository's NixOS configuration to /etc/nixos, preserving
machine-specific hardware-configuration.nix and making a timestamped backup.
The script asks before modifying files and separately before switching systems.

Options:
  --host NAME          NixOS flake configuration to rebuild (default: Snapspc)
  --destination PATH   Configuration destination (default: /etc/nixos)
  --dry-run            Show the proposed file sync; do not change the system
  --no-rebuild         Copy configuration only; do not run nixos-rebuild
  -h, --help           Show this help

Run as your regular user, not as root. The script uses sudo when needed.
EOF
}

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

confirm() {
  local prompt="$1" answer
  [[ -t 0 ]] || fail "confirmation required but stdin is not a terminal; review the changes and run interactively"
  read -r -p "$prompt [y/N] " answer
  [[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]]
}

while (($#)); do
  case "$1" in
    --host)
      (($# >= 2)) || fail "--host needs a value"
      HOST_NAME="$2"
      shift 2
      ;;
    --destination)
      (($# >= 2)) || fail "--destination needs a value"
      NIXOS_DEST="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --no-rebuild)
      NO_REBUILD=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      fail "unknown option: $1 (use --help)"
      ;;
  esac
done

[[ "$EUID" -ne 0 ]] || fail "run as your regular user, not with sudo; the script requests sudo for privileged steps"
[[ -e /etc/NIXOS ]] || fail "this installer targets NixOS"
[[ -d "$NIXOS_SOURCE" && -f "$NIXOS_SOURCE/flake.nix" && -f "$NIXOS_SOURCE/configuration.nix" ]] \
  || fail "expected NixOS flake files under $NIXOS_SOURCE"
grep -Fq "nixosConfigurations.$HOST_NAME" "$NIXOS_SOURCE/flake.nix" \
  || fail "host '$HOST_NAME' is not declared in $NIXOS_SOURCE/flake.nix"

for command_name in sudo rsync nixos-rebuild nix; do
  command -v "$command_name" >/dev/null 2>&1 || fail "required command not found: $command_name"
done

printf '\nWehttamSnaps-NixOS installer\n'
printf 'Repository config: %s\nDestination:       %s\nFlake host:        %s\n' \
  "$NIXOS_SOURCE" "$NIXOS_DEST" "$HOST_NAME"
printf '\nThis repository is tailored to the Snapspc host. Review its hardware,\nusers, disk mounts, enabled services, and GPU settings before applying it\nto another machine. The existing destination hardware-configuration.nix\nwill be preserved and never replaced.\n\n'

if ((DRY_RUN)); then
  printf 'Dry run: no files will be changed and no system rebuild will run.\n'
  if [[ -d "$NIXOS_DEST" ]]; then
    sudo rsync --archive --verbose --dry-run \
      --exclude='/hardware-configuration.nix' --exclude='/.git' \
      "$NIXOS_SOURCE/" "$NIXOS_DEST/"
  else
    printf 'Destination does not exist yet; would create it and copy the flake files.\n'
  fi
  exit 0
fi

confirm "Proceed with installing the NixOS configuration files?" \
  || { printf 'Cancelled; no changes made.\n'; exit 0; }

if [[ -d "$NIXOS_DEST" ]]; then
  BACKUP_PATH="${NIXOS_DEST}.backup.$(date +%Y%m%d-%H%M%S)"
  printf 'Creating backup: %s\n' "$BACKUP_PATH"
  sudo cp -a -- "$NIXOS_DEST" "$BACKUP_PATH"
else
  printf 'Creating destination: %s\n' "$NIXOS_DEST"
  sudo mkdir -p -- "$NIXOS_DEST"
fi

printf 'Copying repository configuration (preserving hardware-configuration.nix)...\n'
sudo rsync --archive --verbose \
  --exclude='/hardware-configuration.nix' --exclude='/.git' \
  "$NIXOS_SOURCE/" "$NIXOS_DEST/"

if [[ ! -f "$NIXOS_DEST/hardware-configuration.nix" ]]; then
  printf 'No machine hardware configuration found; generating one for this system...\n'
  sudo nixos-generate-config --show-hardware-config \
    | sudo tee "$NIXOS_DEST/hardware-configuration.nix" >/dev/null
fi

printf '\nConfiguration files are installed in %s.\n' "$NIXOS_DEST"
if ((NO_REBUILD)); then
  printf 'Skipped rebuild (--no-rebuild). Review the files, then apply manually:\n'
  printf '  sudo nixos-rebuild switch --flake %q#%q --option experimental-features "nix-command flakes"\n' \
    "$NIXOS_DEST" "$HOST_NAME"
  exit 0
fi

printf '\nThe next step evaluates, builds, and activates the selected system generation.\n'
if confirm "Run nixos-rebuild switch for $HOST_NAME now?"; then
  sudo nixos-rebuild switch --flake "$NIXOS_DEST#$HOST_NAME" \
    --option experimental-features "nix-command flakes"
  printf '\nNixOS rebuild completed. A reboot may be needed for kernel or boot changes.\n'
else
  printf 'Skipped rebuild. Apply later with:\n'
  printf '  sudo nixos-rebuild switch --flake %q#%q --option experimental-features "nix-command flakes"\n' \
    "$NIXOS_DEST" "$HOST_NAME"
fi

printf '\nBackup (if one existed): %s\n' "${BACKUP_PATH:-not created}"
printf 'WS Control Center source build instructions: %s/docs/WS-CONTROL-CENTER.md\n' "$REPO_DIR"

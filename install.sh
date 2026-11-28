#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NIXOS_REPO="$REPO_DIR/nixos"
NIXOS_DEST="/etc/nixos"
HOST_NAME="${1:-Snapspc}"

echo "=================================================================="
echo "  🪐 WehttamSnaps-NixOS Full System & Dotfiles Restore"
echo "  Repo : $REPO_DIR"
echo "  Host : $HOST_NAME"
echo "=================================================================="
echo ""

# ------------------------------------------------------------------
# 1. Restore /etc/nixos (preserving target machine's hardware-configuration.nix)
# ------------------------------------------------------------------
if [[ ! -d "$NIXOS_REPO" ]]; then
    echo "❌ Could not find $NIXOS_REPO in repository!"
    exit 1
fi

echo "📦 Backing up existing $NIXOS_DEST to ${NIXOS_DEST}.bak.$(date +%Y%m%d-%H%M%S)..."
sudo cp -a "$NIXOS_DEST" "${NIXOS_DEST}.bak.$(date +%Y%m%d-%H%M%S)"

echo "❄️  Syncing NixOS flake, modules, and assets to $NIXOS_DEST..."
sudo rsync -a --delete \
    --exclude='hardware-configuration.nix' \
    --exclude='.git' \
    "$NIXOS_REPO/" "$NIXOS_DEST/"

# Ensure a valid hardware-configuration.nix exists on the target machine
if [[ ! -f "$NIXOS_DEST/hardware-configuration.nix" ]]; then
    if [[ -f "$NIXOS_REPO/hardware-configuration.nix" ]]; then
        echo "⚠️  No hardware-configuration.nix found in $NIXOS_DEST; copying repo fallback..."
        sudo cp "$NIXOS_REPO/hardware-configuration.nix" "$NIXOS_DEST/hardware-configuration.nix"
    else
        echo "🔧 Generating fresh hardware-configuration.nix..."
        sudo nixos-generate-config --show-hardware-config | sudo tee "$NIXOS_DEST/hardware-configuration.nix" > /dev/null
    fi
fi

# ------------------------------------------------------------------
# 2. Rebuild NixOS Flake
# ------------------------------------------------------------------
echo ""
echo "🚀 Building and switching NixOS configuration (#$HOST_NAME)..."
sudo nixos-rebuild switch --flake "$NIXOS_DEST#$HOST_NAME" --option experimental-features "nix-command flakes"

# ------------------------------------------------------------------
# 3. Stow All Dotfiles Back to $HOME
# ------------------------------------------------------------------
echo ""
echo "🔗 Stowing dotfiles from $REPO_DIR -> $HOME..."

if ! command -v stow >/dev/null 2>&1; then
    echo "❌ GNU Stow not found even after rebuild; check base.nix packages."
    exit 1
fi

# Find all top-level package directories (excluding nixos, docs, and hidden folders)
mapfile -t STOW_PKGS < <(
    find "$REPO_DIR" -mindepth 1 -maxdepth 1 -type d \
        ! -name "nixos" \
        ! -name "docs" \
        ! -name ".*" \
        -printf '%f\n' | sort
)

if (( ${#STOW_PKGS[@]} > 0 )); then
    for pkg in "${STOW_PKGS[@]}"; do
        echo "  → Stowing $pkg..."
        # Back up any conflicting real files/folders before stowing
        while IFS= read -r rel_path; do
            target="$HOME/$rel_path"
            if [[ -e "$target" && ! -L "$target" ]]; then
                echo "    📦 Backing up conflicting $target -> ${target}.pre-stow"
                mv "$target" "${target}.pre-stow"
            fi
        done < <(cd "$REPO_DIR/$pkg" && find . -mindepth 1 \( -type f -o -type l \) | sed 's|^\./||')

        stow -d "$REPO_DIR" -t "$HOME" --restow "$pkg"
    done
else
    echo "ℹ️  No dotfile package folders found to stow yet."
fi

# ------------------------------------------------------------------
# 4. Post-Install Desktop & Flatpak Setup
# ------------------------------------------------------------------
echo ""
echo "🛠️  Applying user desktop defaults..."

if command -v flatpak >/dev/null 2>&1; then
    flatpak remote-add --if-not-exists flathub https://flathub.org || true
fi

if command -v xdg-mime >/dev/null 2>&1 && [[ -f /run/current-system/sw/share/applications/dev.noctalia.luciole.desktop ]]; then
    xdg-mime default dev.noctalia.luciole.desktop inode/directory || true
fi

if [[ -f /run/current-system/sw/share/dbus-1/services/dev.noctalia.luciole.FileManager1.service ]]; then
    mkdir -p "$HOME/.local/share/dbus-1/services"
    cp /run/current-system/sw/share/dbus-1/services/dev.noctalia.luciole.FileManager1.service \
       "$HOME/.local/share/dbus-1/services/org.freedesktop.FileManager1.service"
fi

echo ""
echo "=================================================================="
echo "  ✅ Restore Complete!"
echo "  Next steps:"
echo "   1. Verify your user password is set: sudo passwd $USER"
echo "   2. Reboot and choose Niri or Umbriel in SDDM"
echo "   3. Run 'inir doctor' inside your session to verify"
echo "=================================================================="

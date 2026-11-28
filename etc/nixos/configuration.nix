{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/base.nix
    ./modules/audio.nix
    ./modules/creative-apps.nix
    ./modules/desktop-common.nix
    ./modules/desktop-niri.nix
    ./modules/desktop-umbriel.nix
    ./modules/filesystems.nix
    ./modules/flatpak.nix
    ./modules/gaming.nix
    ./modules/inir.nix
    ./modules/sound-system.nix
    ./hardware-configuration.nix
    ./modules/ollama.nix
  ];

  # Latest Kernel & Early AMD GPU Load
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.initrd.kernelModules = [ "amdgpu" ];

  # Timezone & Locale
  time.timeZone = "America/Chicago";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Keep KDE Plasma 6 alongside Niri & Umbriel
  services.desktopManager.plasma6.enable = true;
  services.printing.enable = true;

  # Pick the default session shown in SDDM (all three—Umbriel, Niri, and Plasma—remain selectable)
  services.displayManager.defaultSession = lib.mkForce "umbriel";

  # User description & extra packages (merged with base.nix)
  users.users."wehttamsnaps" = {
    description = "Wehttamsnaps";
    packages = with pkgs; [ kdePackages.kate ];
  };

  # Automatic Garbage Collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  system.stateVersion = "26.05";
}


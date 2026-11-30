{ pkgs, ... }:
{
  services.displayManager.sddm = { enable = true; wayland.enable = true; };

  # Enable Luciole & GVfs (required for Trash, drives, and SMB/SFTP network shares)
  programs.luciole.enable = true;
  services.gvfs.enable = true;

  # Set Luciole as the default FileChooser portal across Niri and Umbriel
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config = {
      common = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
      };
      niri = {
        default = [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
      };
      umbriel = {
        default = [ "umbriel" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
      };
    };
  };

  # Set Luciole as the default application when opening folders
  xdg.mime.defaultApplications = {
    "inode/directory" = [ "dev.noctalia.luciole.desktop" ];
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  fonts.packages = with pkgs; [ noto-fonts noto-fonts-color-emoji nerd-fonts.jetbrains-mono ];

  environment.systemPackages = with pkgs; [
    # Core Wayland & Desktop Plumbing
    jq
    wl-clipboard
    xwayland-satellite
    quickshell
    cliphist
    grim
    slurp
    numlockx
    kdePackages.polkit-kde-agent-1
    kdePackages.syntax-highlighting
    kdePackages.kirigami
    kdePackages.kdialog
    rofi
    openrgb
    goverlay
    upscayl
    noctalia
    noctalia-greeter
    greetd
    # Luciole Preview, Thumbnail & Archive Helpers
    ffmpegthumbnailer
    poppler-utils
    _7zz
    xdg-terminal-exec
  ];
}

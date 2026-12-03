{ pkgs, ... }:
{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [ rocmPackages.clr.icd ];
  };
  services.xserver.videoDrivers = [ "amdgpu" ];

  systemd.tmpfiles.rules = [
    "L+ /opt/rocm - - - - ${pkgs.rocmPackages.clr}"
  ];

  # Force Vulkan, DXVK, OpenCL, and ROCm apps (including Steam) onto the RX 7600
  environment.variables = {
    DRI_PRIME = "1002:7480!";
    HSA_OVERRIDE_GFX_VERSION = "11.0.0";
    MESA_VK_DEVICE_SELECT = "1002:7480!";
    DXVK_FILTER_DEVICE_NAME = "RX 7600";
  };

  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };
  programs.gamemode.enable = true;
  services.lact.enable = true;

  environment.systemPackages = with pkgs; [
    vulkan-tools mangohud vkbasalt clinfo libva-utils pciutils
    faugus-launcher lutris wineWow64Packages.stable winetricks
    protonup-qt
  ];
}

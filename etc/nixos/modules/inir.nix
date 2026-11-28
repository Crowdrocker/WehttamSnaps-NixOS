{ ... }:

{
  programs.inir = {
    enable = true;
    users = [ "wehttamsnaps" ];

    # Leave false since desktop-common.nix, desktop-niri.nix, audio.nix, and base.nix
    # already handle Niri, SDDM, PipeWire, NetworkManager, and Bluetooth
    desktop.enable = false;

    # Copies iNiR's starter Niri config to ~/.config/niri only if you don't have one yet
    niriConfig.seed = true;

    # Optional: Enable if you want the Web Apps tab in Material's sidebar (~200 MB)
    # webEngine = true;
  };
}

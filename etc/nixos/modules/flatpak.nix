# <- pkglist/flatpak.txt
# Everything on your Flatpak list is also in nixpkgs, so installing natively is
# more declarative. Flatpak itself stays enabled for anything else.
# (Verify attribute names on search.nixos.org if one fails to evaluate.)
{ pkgs, ... }:
{
  services.flatpak.enable = true;

 environment.systemPackages = with pkgs; [
    discord      # com.discordapp.Discord
    warehouse    # io.github.flattool.Warehouse
    gearlever    # it.mijorus.gearlever (AppImage manager)
    # Install Flatseal via Flatpak instead: flatpak install flathub com.github.tchx84.Flatseal
  ];

  # Optional: add Flathub system-wide on first boot
  systemd.services.flathub-remote = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    path = [ pkgs.flatpak ];
    script = "flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo";
    serviceConfig.Type = "oneshot";
  };
}

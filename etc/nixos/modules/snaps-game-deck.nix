{ pkgs, ... }:

let
  snaps-game-deck = pkgs.stdenv.mkDerivation {
    pname = "snaps-game-deck";
    version = "1.0.0";
    src = ../assets/snaps-game-deck; # expects ./game-launcher and ./ws-games/shell.qml

    nativeBuildInputs = [ pkgs.makeWrapper ];

    installPhase = ''
      mkdir -p $out/bin $out/share/quickshell/ws-games

      install -Dm755 game-launcher $out/libexec/game-launcher
      cp -r ws-games/* $out/share/quickshell/ws-games/

      # Wrap game-launcher with Python and runtime helpers (no DRI_PRIME override)
      makeWrapper ${pkgs.python3}/bin/python3 $out/bin/game-launcher \
        --add-flags "$out/libexec/game-launcher" \
        --prefix PATH : ${pkgs.lib.makeBinPath [
          pkgs.quickshell
          pkgs.xdg-utils
          pkgs.coreutils
          pkgs.gnugrep
        ]}

      # Wrap ws-games QuickShell overlay with game-launcher, niri, and notification/audio tools
      makeWrapper ${pkgs.quickshell}/bin/qs $out/bin/ws-games \
        --add-flags "-c" \
        --add-flags "$out/share/quickshell/ws-games/shell.qml" \
        --prefix PATH : ${pkgs.lib.makeBinPath [
          pkgs.quickshell
          pkgs.niri
          pkgs.libnotify
          pkgs.xdg-utils
          pkgs.coreutils
        ]} \
        --prefix PATH : "$out/bin" \
        --suffix PATH : "/run/current-system/sw/bin:/run/wrappers/bin"
    '';
  };
in
{
  environment.systemPackages = [ snaps-game-deck ];

  # Keeps /usr/bin paths available if external scripts or binds reference them directly
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/game-launcher - - - - /run/current-system/sw/bin/game-launcher"
    "L+ /usr/bin/ws-games - - - - /run/current-system/sw/bin/ws-games"
  ];
}

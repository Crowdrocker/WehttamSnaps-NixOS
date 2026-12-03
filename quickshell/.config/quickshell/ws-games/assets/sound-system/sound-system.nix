{ pkgs, ... }:

let
  wehttamsnaps-sound-system = pkgs.stdenv.mkDerivation {
    pname = "wehttamsnaps-sound-system";
    version = "1.0.0";
    src = ../assets/sound-system;

    nativeBuildInputs = [ pkgs.makeWrapper ];

    installPhase = ''
      mkdir -p $out/bin $out/share/wehttamsnaps/sounds

      install -Dm755 jarvis $out/bin/sound-system
      ln -s $out/bin/sound-system $out/bin/jarvis

      cp -r sounds/* $out/share/wehttamsnaps/sounds/

      wrapProgram $out/bin/sound-system \
        --prefix PATH : ${pkgs.lib.makeBinPath [
          pkgs.pipewire
          pkgs.wireplumber
          pkgs.libnotify
          pkgs.python3
          pkgs.coreutils
          pkgs.gnugrep
        ]}
    '';
  };
in
{
  environment.systemPackages = [ wehttamsnaps-sound-system ];

  # Keeps legacy /usr/bin paths working for existing Niri, Umbriel, and script keybinds
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/sound-system - - - - /run/current-system/sw/bin/sound-system"
    "L+ /usr/bin/jarvis - - - - /run/current-system/sw/bin/jarvis"
  ];
}

{ pkgs, inputs, ... }:

let
  tauriLibs = with pkgs; [
    webkitgtk_4_1
    librsvg
    openssl
    gtk3
    glib
    libsoup_3
    xz
    cairo
    pango
    gdk-pixbuf
    atk
    harfbuzz
    libayatana-appindicator
  ];

  ws-control-center-launcher = pkgs.writeShellScriptBin "ws-control-center" ''
    export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath tauriLibs}:''${LD_LIBRARY_PATH:-}"
    export XDG_DATA_DIRS="${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}:''${XDG_DATA_DIRS:-}"

    BIN="/home/wehttamsnaps/Projects/WS-Control-Center/src-tauri/target/release/ws-control-center"
    if [[ ! -x "$BIN" ]]; then
      echo "❌ Release binary not found at $BIN"
      echo "Build it first with: cd ~/Projects/WS-Control-Center && nix-shell /etc/nixos/modules/Tauri.nix --run 'npm run tauri build -- --no-bundle'"
      exit 1
    fi

    exec "$BIN" "$@"
  '';

  # Installs src/assets/ws-logo.png into the XDG hicolor icon theme so launchers display it
  ws-control-center-icons = pkgs.runCommand "ws-control-center-icons" { } ''
    install -Dm644 "${inputs.ws-control-center}/src/assets/ws-logo.png" \
      "$out/share/icons/hicolor/256x256/apps/ws-control-center.png"
  '';

  ws-desktop-item = pkgs.makeDesktopItem {
    name = "ws-control-center";
    desktopName = "WS Control Center";
    comment = "Local workstation control center";
    exec = "ws-control-center";
    icon = "ws-control-center";
    categories = [ "Utility" "System" ];
    terminal = false;
  };
in
{
  environment.systemPackages = [
    ws-control-center-launcher
    ws-control-center-icons
    ws-desktop-item
  ];
}

{ pkgs, inputs, ... }:

let
  ws-control-center-launcher = pkgs.writeShellScriptBin "ws-control-center" ''
    BIN="/home/wehttamsnaps/Projects/WS-Control-Center/src-tauri/target/release/ws-control-center"

    if [[ ! -x "$BIN" ]]; then
      echo "❌ Release binary not found at $BIN"
      exit 1
    fi

    # Free port 8787 safely without using pkill
    ${pkgs.psmisc}/bin/fuser -k 8787/tcp >/dev/null 2>&1 || true

    exec "$BIN" "$@"
  '';

  ws-control-center-icons = pkgs.runCommand "ws-control-center-icons" { } ''
    install -Dm644 "${inputs.ws-control-center}/src/assets/ws-logo.png" \
      "$out/share/icons/hicolor/256x256/apps/ws-control-center.png"
  '';

  ws-desktop-item = pkgs.makeDesktopItem {
    name = "ws-control-center";
    desktopName = "WS Control Center";
    comment = "Local workstation control center";
    exec = "${ws-control-center-launcher}/bin/ws-control-center";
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

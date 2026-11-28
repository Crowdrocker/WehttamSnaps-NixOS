{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  nativeBuildInputs = with pkgs; [
    pkg-config
    cargo
    rustc
    rustup
    nodejs
    cargo-tauri
    wrapGAppsHook4
  ];

  buildInputs = with pkgs; [
    webkitgtk_4_1
    librsvg
    openssl
    gtk3
    glib
    libsoup_3
    xz
  ];

  shellHook = ''
  export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath [ pkgs.xz ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  export XDG_DATA_DIRS="$GSETTINGS_SCHEMAS_PATH''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
'';
}

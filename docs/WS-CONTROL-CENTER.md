# WS Control Center on NixOS

This guide connects the WS Control Center desktop app to the `WehttamSnaps-NixOS` configuration. The application source is maintained separately at [Crowdrocker/WS-Control-Center](https://github.com/Crowdrocker/WS-Control-Center); this repository provides the Tauri development shell and can run the app's optional Ollama backend as a NixOS service.

## What this integration provides

- A Nix development shell with Rust/Cargo, Node.js, Tauri's Linux build libraries, and the `xz` library needed by the Tauri CLI's native Node binding.
- An optional Ollama system service configured in [`../etc/nixos/modules/ollama.nix`](../etc/nixos/modules/ollama.nix).
- A documented source checkout/build workflow for the upstream Tauri application.

This does **not** vendor or automatically install the application source into the NixOS repository. Keeping the app in its own repository lets it be cloned, updated, and developed independently.

## Requirements and compatibility

- NixOS with flakes enabled for applying the system configuration. `nix-shell` can also evaluate the existing shell file in legacy mode.
- A graphical Linux session (Wayland or X11) and the system libraries supplied by `etc/nixos/modules/Tauri.nix`.
- Network access for cloning the source and fetching Rust/Node dependencies on the first build.

WS Control Center is a Linux-focused Tauri v2 application. Its README identifies Arch Linux as the primary target; other Linux distributions may work. NixOS has been used to build and launch the app with this repository's shell. Some app guidance—especially Mod Organizer 2 setup—is Arch-specific and should be treated as diagnostic notes rather than NixOS installation instructions.

## 1. Apply or verify the NixOS configuration

The flake's host is named `Snapspc`. From the root of this repository, inspect the configuration and apply it with:

```sh
sudo nixos-rebuild switch --flake ./etc/nixos#Snapspc
```

If the repo has been copied to `/etc/nixos` instead, the equivalent is:

```sh
sudo nixos-rebuild switch --flake /etc/nixos#Snapspc
```

Review the proposed changes before confirming. The configuration is tailored to its author's machine; do not apply it blindly to another host.

## 2. Clone WS Control Center

For example, keep the application in `~/Projects`:

```sh
mkdir -p ~/Projects
cd ~/Projects
git clone https://github.com/Crowdrocker/WS-Control-Center.git
cd WS-Control-Center
```

You can choose another checkout location; use that path in the shell commands below.

## 3. Enter the Tauri development shell

From the app directory, load the shell file from this NixOS repository:

```sh
nix-shell /path/to/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix
```

For example, if the NixOS repository is checked out at `~/Projects/WehttamSnaps-NixOS`:

```sh
nix-shell ~/Projects/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix
```

The shell file is a `mkShell` development environment, not a NixOS module. Do not add `Tauri.nix` to the `imports` list in `configuration.nix` or the flake's `modules` list. Changing this shell does not require `nixos-rebuild`.

## 4. Install frontend dependencies and run the app

Inside the project directory and the Nix shell:

```sh
npm ci
npm run build
npm run tauri dev
```

`npm ci` installs the locked dependencies from `package-lock.json`; it does not change the lockfile. If npm reports that the esbuild install script needs approval, review and approve that dependency, then rebuild it:

```sh
npm install-scripts ls
npm install-scripts approve esbuild
npm rebuild esbuild
```

Only approve install scripts for dependencies you trust. Do not remove `package-lock.json` as a first response to an install warning.

The first Tauri run downloads and compiles Rust crates and can take a while. Keep the terminal and shell open while developing. To make a release build without installer bundles:

```sh
npm run tauri build -- --no-bundle
```

The executable is produced under `src-tauri/target/release/`.

## Reopen after closing

If you previously opened the app through the development server, enter the Tauri shell and run it again:

```sh
cd /home/wehttamsnaps/Projects/WS-Control-Center
nix-shell /home/wehttamsnaps/Projects/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix
npm run tauri dev
```

Adjust both paths if you cloned the repositories elsewhere. This method keeps the app in development mode and reflects source changes after a restart.

## Permanent application-menu entry

To launch the already-built release executable from the desktop application menu, first build it:

```sh
cd /home/wehttamsnaps/Projects/WS-Control-Center
nix-shell /home/wehttamsnaps/Projects/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix
npm ci
npm run tauri build -- --no-bundle
```
Or

```sh
cd /home/wehttamsnaps/WS-Control-Center
nix-shell /etc/nixos/modules/Tauri.nix
npm ci
npm run tauri build -- --no-bundle
```
Create a launcher wrapper. The wrapper enters the Nix shell so the Tauri executable can find native NixOS libraries:

```sh
mkdir -p ~/.local/bin ~/.local/share/applications
cat > ~/.local/bin/ws-control-center <<'EOF'
#!/usr/bin/env bash
exec nix-shell /home/wehttamsnaps/Projects/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix --run \
  'exec /home/wehttamsnaps/Projects/WS-Control-Center/src-tauri/target/release/ws-control-center'
EOF
chmod +x ~/.local/bin/ws-control-center
```

Create the desktop entry:

```sh
cat > ~/.local/share/applications/ws-control-center.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=WS Control Center
Comment=Local workstation control center
Exec=/home/wehttamsnaps/.local/bin/ws-control-center
Icon=applications-system
Terminal=false
Categories=Utility;System;
EOF
```

Refresh the desktop databases if your session does not show it immediately:

```sh
update-desktop-database ~/.local/share/applications 2>/dev/null || true
```

The app should then appear in Niri/Noctalia, Umbriel, or other application launchers and can be pinned in the desktop environment. Verify the executable name if Tauri changes it; the current upstream release target is `ws-control-center`.

Keep the source checkout and release build present because the wrapper launches `target/release/ws-control-center` directly. To update a permanent installation, pull and rebuild the source after entering the Tauri shell.

## Ollama integration

The app can connect to a local Ollama service at `127.0.0.1:11434`. The repository's `ollama.nix` enables the service and currently selects `pkgs.ollama-rocm`, intended for supported AMD hardware. Choose one package that matches the machine/GPU in that module; do not assign multiple `package` values. Check the current NixOS and nixpkgs documentation for hardware-specific ROCm/CUDA setup before changing acceleration options.

After applying the system configuration, check the service and API:

```sh
systemctl status ollama
curl http://127.0.0.1:11434/api/tags
```

If no model is installed, use the configured Ollama tooling to download one, or set `services.ollama.loadModels` in the NixOS module and rebuild. Model downloads can use substantial disk space and memory. In WS Control Center, open **Ollama assistant** and refresh the local model list.

The app sends Ollama requests only when you use that feature. It connects to the local API; it does not provide the Ollama model itself.

## Other optional integrations

- **Steam and games:** install Steam and configure its library paths. The app scans standard Linux Steam locations and configured libraries.
- **OBS Studio:** enable OBS WebSocket Server in OBS, normally on local port `4455`; configure the connection in the app.
- **GitHub dotfile backup:** install and authenticate GitHub CLI (`gh auth login`). The app works with an existing repository and asks for confirmation before backup writes.
- **Mod Organizer 2 / Proton:** the app reports diagnostics; its setup guidance is Arch-oriented and does not install these tools for NixOS.

These integrations are optional. The frontend/dashboard can build without Steam, Ollama, OBS, or GitHub CLI, but their corresponding live features need the relevant local service or application.

## Troubleshooting

### `nix develop` says there is no `flake.nix`

The WS Control Center source repository does not currently define a development flake. Use the NixOS repository's shell explicitly:

```sh
nix-shell /path/to/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix
```

### Tauri CLI says `Cannot find native binding` and mentions `liblzma.so.5`

This is a dynamic library lookup failure, not necessarily a missing npm optional dependency. The Tauri shell includes `xz` and adds its library path for the native CLI binding. Exit and re-enter the shell after changing it:

```sh
exit
nix-shell /path/to/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix
npm run tauri dev
```

Avoid deleting the lockfile or reinstalling all dependencies unless the actual error indicates a broken installation.

### Tauri reports missing WebKitGTK, `pkg-config`, or linker libraries

Confirm you entered the Nix shell and that the `Tauri.nix` file includes the Tauri Linux prerequisites. Run `pkg-config --modversion webkit2gtk-4.1` inside the shell; if it fails, verify the `webkitgtk_4_1` package is present and the shell evaluates successfully.

### The permanent launcher cannot find the executable

Confirm the executable exists:

```sh
ls -l /home/wehttamsnaps/Projects/WS-Control-Center/src-tauri/target/release/ws-control-center
```

If you changed the source location, update both the wrapper's `nix-shell` path and executable path. Then set the wrapper executable and refresh the desktop databases:

```sh
chmod +x ~/.local/bin/ws-control-center
update-desktop-database ~/.local/share/applications 2>/dev/null || true
```

### Ollama does not connect or shows no models

Check `systemctl status ollama`, then query `http://127.0.0.1:11434/api/tags`. Verify the service is enabled, a model is available, and the app is using the local default address. GPU acceleration depends on the selected Ollama package and hardware support; the CPU option is a fallback when GPU support is not configured.

### The app opens but Linux integrations show missing items

The app's system and game checks are read-only and use Linux paths/services. Confirm Steam library configuration, executable paths, OBS WebSocket settings, or GitHub CLI authentication as applicable. Arch-specific setup instructions in the app are not automatically portable to NixOS.

### Dotfile Synce

For application files, add it to the repo under a package directory and let GNU Stow manage it? However, source builds should generally stay outside dotfiles. For `/etc/nixos`, do not use Stow: keep it in your Git repo and copy it to `/etc/nixos` with your existing installer.

A recommended layout:

```text
WehttamSnaps-NixOS/
├── etc/nixos/        # NixOS configuration
├── ws-control-center/
│   └── .local/bin/ws-control-center
└── install.sh
```

And for `/etc/nixos` sync:

```bash
sudo rsync -a --delete \
  --exclude='hardware-configuration.nix' \
  ./etc/nixos/ /etc/nixos/
```

The executable build can remain at:

```text
~/WS-Control-Center/src-tauri/target/release/ws-control-center
```

Use `git` for `/etc/nixos` and Stow only for user dotfiles. Avoid putting generated Rust/Node build directories in dotfiles.

## Useful links

- [WS Control Center source and upstream README](https://github.com/Crowdrocker/WS-Control-Center)
- [Tauri v2 Linux prerequisites](https://v2.tauri.app/start/prerequisites/#linux)
- [NixOS configuration flake](../etc/nixos/flake.nix)
- [Tauri development shell](../etc/nixos/modules/Tauri.nix)
- [Ollama NixOS module](../etc/nixos/modules/ollama.nix)

# Development environments

## Optional WS Control Center add-on

[WS Control Center](https://github.com/Crowdrocker/WS-Control-Center) is a separate, optional companion application. It is not required to install, boot, configure, or maintain WehttamSnaps-NixOS. The NixOS system remains fully usable without it.

The application has its own source repository, release/build lifecycle, and dependencies. This NixOS repository only provides supporting development dependencies through a Tauri development shell and can optionally host Ollama as a local service.

See [WS Control Center add-on](WS-CONTROL-CENTER.md) for its purpose, feature boundaries, setup, and NixOS-specific build notes.

Follow the dedicated [WS Control Center on NixOS guide](WS-CONTROL-CENTER.md) for:
- Cloning the application source.
- Entering the Tauri development shell.
- Installing frontend dependencies.
- Running the app in development mode.
- Building the release executable.
- Creating a desktop launcher.
- Connecting to local Ollama and optional integrations.

## Tauri development shell

The shell is defined in `etc/nixos/modules/Tauri.nix`. It is a `mkShell` environment, not a NixOS module. Do not add it to `configuration.nix` imports.

From the WS Control Center source directory:

```bash
nix-shell /path/to/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix
npm ci
npm run build
npm run tauri dev
```

Replace the path with the actual location of this repository.

## Common development tools

The base system module includes compilers, build systems, Git, GitHub CLI, Node package managers, Go, Python, and common CLI tools.

Check versions:

```bash
git --version
nix --version
node --version
npm --version
rustc --version
cargo --version
```

Not every language toolchain is necessarily available in every shell. Enter the project's declared development environment first.

## Keep projects separate

The NixOS configuration, WS Control Center source, and generated application builds have separate responsibilities:
- NixOS repository: operating-system configuration and development dependencies.
- WS Control Center repository: app source and frontend/backend implementation.
- Build output: generated binaries and caches, normally not committed to Git.

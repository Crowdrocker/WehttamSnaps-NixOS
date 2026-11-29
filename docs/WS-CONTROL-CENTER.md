# Optional add-on: WS Control Center

[WS Control Center](https://github.com/Crowdrocker/WS-Control-Center) is an optional companion desktop application for the WehttamSnaps workstation. It is maintained separately from this NixOS configuration.

<badge>Optional</badge>

You do **not** need WS Control Center to install or use WehttamSnaps-NixOS. It does not replace NixOS modules, Niri, Umbriel, system settings, or the install script. Treat it as an extra user application that can be installed when its features are useful.

## What it provides

The current project README describes it as a local-first Tauri v2 desktop application for Linux gaming and creator workflows.

| Feature | Purpose |
|---|---|
| Steam library | Read-only scan of standard Steam locations and registered libraries for installed game manifests |
| App launcher | Save selected executable paths and launch them directly after confirmation |
| MO2 / Proton diagnostics | Inspect compatibility components and provide setup guidance; does not install or modify Proton prefixes |
| Ollama assistant | Connect to a local Ollama API at `127.0.0.1:11434`; chat history is held in memory |
| Dotfile backup | Preview selected home-directory files and back them up to an existing GitHub repository after confirmation |
| System tools | Display local OS, kernel, CPU, memory, and uptime information |
| OBS integration | Read OBS/WebSocket version, current program scene, and scene list from the local WebSocket server |

Feature availability and safety behavior can change as the companion project evolves. Consult its own README before using a feature.

## What it does not do

The current project README explicitly describes several boundaries:

- It does not install packages or automatically configure MO2, Proton, Wine, or game prefixes.
- It does not provide OBS scene switching, recording, or streaming controls; the current OBS integration is informational/read-only.
- It does not connect to a remote OBS host; its OBS integration connects to `127.0.0.1`.
- It does not execute shell commands through its application launcher.
- It does not automatically synchronize the entire home directory.
- It does not scan selected dotfile contents for secrets. Review selected files before backing them up.
- It does not require Ollama; the assistant is an optional local integration.

These boundaries are important: do not assume the app can perform an action just because it displays information about that subsystem.

## Relationship to this NixOS repository

The projects have separate responsibilities:

| Repository | Responsibility |
|---|---|
| `WehttamSnaps-NixOS` | NixOS system configuration, desktop environment, hardware support, services, and dotfile source |
| `WS-Control-Center` | Optional Tauri desktop application and its own app-level integrations |

The NixOS repository includes `etc/nixos/modules/Tauri.nix`, a development shell for building Tauri applications. It is a developer convenience, not an application installer and not a runtime dependency of the NixOS system.

The NixOS configuration also has an optional Ollama service module. You may run WS Control Center without enabling Ollama; the assistant feature simply will not be available until a local Ollama service is installed and running.

## Build on NixOS

The companion application's README lists Node.js LTS, npm, Rust stable/Cargo, WebKitGTK 4.1, and a C/C++ toolchain among its development requirements. On NixOS, use the repository's Tauri development shell where practical.

From a clone of the NixOS repository:

```bash
nix-shell /path/to/WehttamSnaps-NixOS/etc/nixos/modules/Tauri.nix
```

Then, in the separate WS Control Center repository:

```bash
git clone https://github.com/Crowdrocker/WS-Control-Center.git
cd WS-Control-Center
npm ci
npm run tauri dev
```

Build:

```bash
npm run build
npm run tauri build
```

The app's release outputs are written under `src-tauri/target/release/`. Bundle formats depend on the host and available packaging tools. Inspect the generated files before attempting installation.

> [!NOTE]
> The companion README documents Arch Linux and Debian/Ubuntu prerequisite commands. Do not run those distribution-specific package-manager commands on NixOS. Use Nix-provided development dependencies instead.

## Optional integrations

### Ollama

The application expects a local Ollama API at:

```text
http://127.0.0.1:11434
```

If using the NixOS repository's Ollama module, check the service:

```bash
systemctl status ollama
curl http://127.0.0.1:11434/api/tags
```

Download a model using your normal Ollama workflow. Model storage can be large; check available disk space first.

### OBS Studio

The app's current OBS integration reads information from a local OBS WebSocket server. In OBS, enable the WebSocket server under **Tools → WebSocket Server Settings** and check the configured port (normally `4455`).

The application README says it connects only to `127.0.0.1`. It currently reports the current scene and scene list; it does not switch scenes or control streaming/recording.

### GitHub dotfile backup

The dotfile backup feature uses GitHub CLI authentication and an existing repository. The app previews selected files and requires confirmation before creating a commit. The README documents per-file and total size limits, and warns that file contents are not scanned for secrets.

Before confirming a backup:
1. Review every selected file.
2. Remove tokens, passwords, private keys, and other secrets.
3. Confirm the destination repository and its visibility.
4. Keep a separate backup of important files.

## Updates and support

Update WS Control Center from its own Git repository and follow that repository's README and release notes. Updating this NixOS repository does not automatically update the app, and updating the app does not automatically change the NixOS system.

- [WS Control Center source and instructions](https://github.com/Crowdrocker/WS-Control-Center)
- [NixOS system documentation](../README.md)

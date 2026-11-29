# Gaming

The gaming stack is primarily configured in `etc/nixos/modules/gaming.nix`.

## Included components

The current module configures:
- Steam and Gamescope session support.
- GameMode.
- LACT.
- Vulkan and graphics diagnostics (`vulkan-tools`, `clinfo`, `libva-utils`).
- MangoHud and vkBasalt.
- Faugus Launcher, Lutris, Wine, Winetricks, and ProtonUp-Qt.
- AMD graphics libraries and RX 7600 selection overrides.

## Steam

Steam is enabled declaratively:

```nix
programs.steam = {
  enable = true;
  gamescopeSession.enable = true;
};
```

After rebuilding, launch Steam from the application launcher. Sign in and configure library folders through Steam's settings.

## Proton and compatibility tools

Use Steam's compatibility settings to select Proton versions per game. ProtonUp-Qt is available for managing additional compatibility tool builds. Keep game-specific launch options documented separately so they can be reverted.

## Performance overlays

- MangoHud: performance metrics overlay.
- GOverlay: graphical configuration frontend.
- GameMode: request performance-oriented system settings while a game runs.
- LACT: AMD GPU monitoring and tuning.

Do not apply aggressive GPU overclocks or voltage changes without understanding the thermal and stability consequences.

## Diagnostics

```bash
vulkaninfo --summary
glxinfo -B
gamemoded -t
lact --help
```

Check GPU selection overrides in `modules/gaming.nix` if games launch on the wrong adapter.

## Storage and libraries

Game libraries may reside on mounted volumes. Verify that the mounts in `modules/filesystems.nix` are correct and available before adding those paths in Steam or another launcher. See [Storage](STORAGE.md).

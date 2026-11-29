# Hardware and graphics

This repository is tuned for the `Snapspc` workstation and must be reviewed before reuse on different hardware.

The current gaming module explicitly targets an AMD Radeon RX 7600 by setting `MESA_VK_DEVICE_SELECT` to PCI ID `1002:7480` and `DXVK_FILTER_DEVICE_NAME` to `RX 7600`. The host hardware discussed during project setup includes a Ryzen 5 9600X and Radeon RX 7600; verify the current machine with the commands below rather than relying on an old parts list.

## Inspect hardware

```bash
lscpu
lspci -nnk | grep -A3 -E 'VGA|3D|Display'
ls -l /dev/dri
vulkaninfo --summary
glxinfo -B
```

For VA-API:

```bash
vainfo
```

## AMD graphics configuration

`etc/nixos/modules/gaming.nix`:
- Enables graphics support and 32-bit graphics.
- Adds the ROCm CLR ICD.
- Selects the `amdgpu` X server driver.
- Adds an `/opt/rocm` compatibility symlink.
- Sets environment variables intended to select the RX 7600 for Vulkan, DXVK, and ROCm workloads.

These environment variables are hardware-specific. In particular, do not copy the RX 7600 PCI ID or device name into a machine with a different GPU.

## GPU selection checks

```bash
printenv | grep -E 'HSA_OVERRIDE_GFX_VERSION|MESA_VK_DEVICE_SELECT|DXVK_FILTER_DEVICE_NAME'
vulkaninfo --summary
```

If the wrong GPU is selected, compare `lspci -nnk` and `vulkaninfo` output with the selectors in `gaming.nix`. Remove or adjust overrides only after identifying the correct PCI device and verifying application behavior.

## Kernel

`configuration.nix` currently selects `pkgs.linuxPackages_latest` and requests the `amdgpu` module in the initrd. A newer kernel can improve hardware support but may also introduce regressions. Keep an older working generation available.

## Monitors

Display layout and refresh rates are usually controlled by the compositor configuration rather than the NixOS graphics module. Review `niri/.config/niri/` and the relevant Umbriel configuration. Use:

```bash
wlr-randr
```

when supported by the active compositor, or inspect the compositor's own output tools and logs.

## Important

Do not reuse `hardware-configuration.nix` or filesystem UUIDs from another machine. The installer deliberately preserves the target system's generated hardware configuration.

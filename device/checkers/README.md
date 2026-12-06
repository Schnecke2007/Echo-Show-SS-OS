# Strontium Linux – Echo Show 5 (1st generation)

Target: Amazon Echo Show 5, H23K37 / board codename `checkers`.

This downstream ARM64 port follows the official Strontium Linux Home package selection. It builds the original Strontianite Flutter application from the upstream source for Linux AArch64; the upstream x86_64 prebuilt archive is not reused.

## Current output

GitHub Actions builds:
1. Original Strontianite for Linux AArch64.
2. Fedora 45 AArch64 rootfs using the official Strontium Home package selection.
3. An ext4 root-filesystem component compressed as `strontium-checkers-rootfs.ext4.xz`.

**This is a root filesystem component only, not a complete or flashable Echo Show image.** It does not contain the device bootloader, Echo boot image, device tree, kernel, recovery, vendor firmware, known-good partition table or verified installer. Do not flash it as a complete image or write it to an unknown partition.

## Why the official ISO cannot be flashed directly

The published `strontium-home.iso` is a generic desktop/install medium. The Echo Show 5 uses an MT8163-based ARM64 kernel/boot chain and a device-specific partition layout. The ISO cannot be converted by renaming or repacking. This port rebuilds the official Home package configuration for AArch64 and compiles the original shell for AArch64, while the Echo-specific boot/kernel layer remains separate.

Official sources: [Strontium Core](https://github.com/strontium-linux/core), [Strontianite](https://github.com/strontium-linux/strontianite), [official ISO](https://sourceforge.net/projects/strontium-linux/files/v1.0.0/).

## Hardware and remaining work

The first-generation `checkers` uses MediaTek MT8163, 1 GB RAM, 8 GB eMMC, an ARM64 4.9.337 kernel, ST7701S display, Goodix touch, MT7668 Wi-Fi/Bluetooth and device-specific audio/mute/camera hardware.

Before an image can be called flashable, this project still needs the exact supported kernel, modules, DTB and firmware; verified boot format and boot hand-off; partition-aware packaging/installer; backup/recovery/rollback; and real-device validation of display, touch, Wi-Fi, Bluetooth, audio, microphone mute and camera.

TECHO5 is used only as a hardware reference; its Alpine userspace is not used.
